# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Middleware::OrganizationRouting, feature_category: :organization do
  let_it_be(:organization) { create(:organization, path: 'my-org') }
  let_it_be(:user) { create(:user, organization: organization) }
  let(:middleware) { described_class.new }
  let(:mock_rails_app) { instance_double(ActionDispatch::Routing::RouteSet) }

  before do
    allow(Rails.application).to receive(:routes).and_return(mock_rails_app)
  end

  shared_context 'with nonexistent organization path' do
    let(:path) { '/o/nonexistent-org/projects' }
    let(:path_parameters) { { organization_path: 'nonexistent-org', path: 'projects' } }
  end

  shared_context 'with authenticated user' do
    let(:warden) { instance_double(Warden::Proxy) }

    before do
      allow(warden).to receive(:authenticated?).with(:user).and_return(true)
      allow(warden).to receive(:user).with(:user).and_return(user)
    end
  end

  shared_context 'with unauthenticated user' do
    let(:warden) { instance_double(Warden::Proxy) }

    before do
      allow(warden).to receive(:authenticated?).with(:user).and_return(false)
    end
  end

  shared_context 'when Rails app returns success' do
    before do
      allow(mock_rails_app).to receive(:call).and_return([200, {}, ['OK']])
    end
  end

  shared_examples 'sets organization context' do
    include_context 'when Rails app returns success'

    it 'sets Current.organization' do
      middleware.call(env)
      expect(Current.organization).to eq(organization)
      expect(Current.organization_assigned).to be(true)
    end
  end

  shared_examples 'does not set organization context' do
    it 'does not set Current.organization' do
      middleware.call(env)
      expect(Current.organization_assigned).to be_falsy
    end
  end

  shared_examples 'routes through Rails' do |expected_path:|
    it "routes to #{expected_path}" do
      expect(mock_rails_app).to receive(:call) do |passed_env|
        expect(passed_env['PATH_INFO']).to eq(expected_path)
        [200, {}, ['OK']]
      end
      middleware.call(env)
    end
  end

  shared_examples 'strips org prefix and preserves original path' do |expected_path:|
    it 'strips org prefix and preserves original path in action_dispatch.original_path' do
      middleware.call(env)
      expect(env['PATH_INFO']).to eq(expected_path)
      expect(env['action_dispatch.original_path']).to eq(path)
    end
  end

  describe '#call' do
    let(:base_env) do
      {
        'REQUEST_METHOD' => 'GET',
        'QUERY_STRING' => '',
        'rack.input' => StringIO.new
      }
    end

    let(:env) do
      base_env.merge(
        'PATH_INFO' => path,
        'REQUEST_URI' => path,
        'action_dispatch.request.path_parameters' => path_parameters,
        'warden' => warden
      )
    end

    let(:warden) { nil }

    let(:path) { '/o/my-org/projects' }
    let(:path_parameters) { { organization_path: 'my-org', path: 'projects' } }

    # Reset Current.organization before each test
    before do
      Current.reset
    end

    context 'when organization exists' do
      include_examples 'routes through Rails', expected_path: '/projects'
      include_examples 'sets organization context'

      context 'with successful routing' do
        include_context 'when Rails app returns success'

        include_examples 'strips org prefix and preserves original path', expected_path: '/projects'
      end

      context 'with query parameters' do
        let(:query_params) { 'page=2&per_page=20' }
        let(:path) { "/o/my-org/projects?#{query_params}" }

        before do
          env['QUERY_STRING'] = query_params
        end

        include_examples 'routes through Rails', expected_path: '/projects'

        context 'when preserving parameters' do
          include_context 'when Rails app returns success'

          it 'preserves query parameters' do
            middleware.call(env)
            expect(env['QUERY_STRING']).to eq(query_params)
          end
        end
      end

      context 'with nested paths' do
        let(:path) { '/o/my-org/projects/123/issues' }
        let(:path_parameters) { { organization_path: 'my-org', path: 'projects/123/issues' } }

        include_examples 'routes through Rails', expected_path: '/projects/123/issues'

        context 'when preserving paths' do
          include_context 'when Rails app returns success'

          include_examples 'strips org prefix and preserves original path',
            expected_path: '/projects/123/issues'
        end
      end

      context 'with different HTTP methods' do
        %w[GET POST PUT PATCH DELETE].each do |method|
          context "with #{method} request" do
            before do
              env['REQUEST_METHOD'] = method
            end

            include_examples 'routes through Rails', expected_path: '/projects'

            it "preserves HTTP method" do
              expect(mock_rails_app).to receive(:call) do |passed_env|
                expect(passed_env['REQUEST_METHOD']).to eq(method)
                [200, {}, ['OK']]
              end
              middleware.call(env)
            end
          end
        end
      end

      context 'with root organization path' do
        let(:path) { '/o/my-org/' }
        let(:path_parameters) { { organization_path: 'my-org', path: nil } }

        include_examples 'routes through Rails', expected_path: '/'
      end
    end

    context 'when organization does not exist' do
      include_context 'with nonexistent organization path'

      it 'returns 404 without routing' do
        response = middleware.call(env)
        expect(response).to eq([404, { 'Content-Type' => 'text/html' }, ['Organization not found']])
      end

      include_examples 'does not set organization context'
    end

    context 'when user is logged in' do
      include_context 'with authenticated user'
      include_context 'when Rails app returns success'

      include_examples 'routes through Rails', expected_path: '/projects'
      include_examples 'sets organization context'

      context 'and organization path does not exist' do
        include_context 'with nonexistent organization path'

        it 'falls back to user organization' do
          middleware.call(env)
          expect(Current.organization).to eq(organization)
        end
      end

      context 'and organization path is different to users organization' do
        let_it_be(:other_organization) { create(:organization, path: 'other-org') }
        let(:path) { '/o/other-org/projects' }
        let(:path_parameters) { { organization_path: 'other-org', path: 'projects' } }

        # include_examples 'routes through Rails', expected_path: '/projects'

        it 'uses the organization from the path, not the users organization' do
          middleware.call(env)
          expect(Current.organization).to eq(other_organization)
          expect(Current.organization).not_to eq(user.organization)
        end

        it 'sets Current.organization_assigned' do
          middleware.call(env)
          expect(Current.organization_assigned).to be(true)
        end
      end
    end
  end
end
