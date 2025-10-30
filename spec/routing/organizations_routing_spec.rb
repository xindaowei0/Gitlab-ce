# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Organization routes', feature_category: :organization do
  RSpec.shared_examples 'organization route exclusion' do |route_path|
    describe "route exclusion for #{route_path}" do
      it 'does not route through organization middleware' do
        # The route should be excluded by the constraint and not reach the middleware
        expect(get(route_path)).to route_to_route_not_found
      end
    end
  end

  RSpec.shared_examples 'organization route inclusion' do |route_path, expected_stripped_path|
    describe "route inclusion for #{route_path}" do
      let_it_be(:organization) { create(:organization, path: 'my-org') }
      let(:middleware) { Gitlab::Middleware::OrganizationRouting.new }
      let(:mock_rails_app) { instance_double(ActionDispatch::Routing::RouteSet) }

      let(:env) do
        {
          'REQUEST_METHOD' => 'GET',
          'PATH_INFO' => route_path,
          'REQUEST_URI' => route_path,
          'QUERY_STRING' => '',
          'rack.input' => StringIO.new,
          'action_dispatch.request.path_parameters' => path_parameters,
          'warden' => nil
        }
      end

      let(:path_parameters) do
        # Extract organization_path and remaining path from the route
        match = route_path.match(%r{^/o/([^/]+)(?:/(.*))?$})
        if match
          {
            organization_path: match[1],
            path: match[2]
          }
        else
          {}
        end
      end

      before do
        allow(Rails.application).to receive(:routes).and_return(mock_rails_app)
        allow(mock_rails_app).to receive(:call).and_return([200, {}, ['OK']])
        Current.reset
      end

      it 'routes through organization middleware' do
        expect(get(route_path)).to be_routable
      end

      it 'strips organization prefix from PATH_INFO' do
        middleware.call(env)
        expect(env['PATH_INFO']).to eq(expected_stripped_path)
      end

      it 'preserves original path in action_dispatch.original_path' do
        middleware.call(env)
        expect(env['action_dispatch.original_path']).to eq(route_path)
      end

      it 'sets organization context' do
        middleware.call(env)
        expect(Current.organization).to eq(organization)
      end
    end
  end

  it 'ensures organization_path is constrained' do
    expect(get('/o/admin/projects/new')).to route_to_route_not_found
  end

  describe 'excluded routes from organization routing' do
    it_behaves_like 'organization route exclusion', '/o/my-org/api/v4/projects'
    it_behaves_like 'organization route exclusion', '/o/my-org/api/graphql'
    it_behaves_like 'organization route exclusion', '/o/my-org/api/glql'
  end

  describe 'included routes from organization routing' do
    it_behaves_like 'organization route inclusion', '/o/my-org/projects/my-api-project', '/projects/my-api-project'
    it_behaves_like 'organization route inclusion', '/o/my-org/groups/api-team', '/groups/api-team'
    it_behaves_like 'organization route inclusion', '/o/my-org/dashboard/projects', '/dashboard/projects'
  end

  describe '/o' do
    specify "to organizations/organizations#index" do
      expect(get("/o")).to route_to('organizations/organizations#index')
    end
  end

  describe 'root' do
    specify "to root#index" do
      expect(get("/o/my-org")).to route_to('root#index', organization_path: 'my-org')
    end
  end

  describe 'projects' do
    specify "to #new" do
      expect(get("/o/my-org/projects/new")).to route_to('projects#new', organization_path: 'my-org')
    end

    specify "to #create" do
      expect(post("/o/my-org/projects")).to route_to('projects#create', organization_path: 'my-org')
    end
  end

  describe 'groups' do
    specify "to #new" do
      expect(get("/o/my-org/groups/new")).to route_to('groups#new', organization_path: 'my-org')
    end

    specify "to #create" do
      expect(post("/o/my-org/groups")).to route_to('groups#create', organization_path: 'my-org')
    end
  end

  describe 'project dashboards' do
    specify "to #index" do
      expect(get("/o/my-org/dashboard/projects")).to route_to("dashboard/projects#index", organization_path: 'my-org')
    end

    %w[
      contributed
      starred
      personal
      member
      inactive
    ].each do |action|
      specify "to #{action}" do
        expect(get("/o/my-org/dashboard/projects/#{action}")).to route_to("dashboard/projects#index",
          organization_path: 'my-org')
      end
    end
  end

  describe 'groups dashboards' do
    specify "to #index" do
      expect(get("/o/my-org/dashboard/groups")).to route_to("dashboard/groups#index", organization_path: 'my-org')
    end

    %w[
      member
      inactive
    ].each do |action|
      specify "to #{action}" do
        expect(get("/o/my-org/dashboard/groups/#{action}")).to route_to("dashboard/groups#index",
          organization_path: 'my-org')
      end
    end
  end
end
