# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::ObservabilityController, feature_category: :observability do
  let(:group) { create(:group, :public) }
  let(:user) { create(:user, color_mode_id: Gitlab::ColorModes::APPLICATION_DARK) }

  before do
    group.add_maintainer(user)
    sign_in(user)
  end

  shared_examples 'redirects to 404' do
    it 'returns 404' do
      subject

      expect(response).to have_gitlab_http_status(:not_found)
    end
  end

  describe 'GET #show' do
    subject(:observability_page) { get group_observability_path(group, '') }

    context 'when feature flag is enabled' do
      before do
        stub_feature_flags(observability_sass_features: group)
        stub_env('O11Y_URL', 'https://o11y.gitlab.com')
        allow(JSONWebToken::O11yToken).to receive(:generate_tokens).and_return({ 'testToken' => 'value' })
      end

      context 'with incorrect permissions' do
        let(:user) { create(:user) }

        before do
          group.add_developer(user)
          sign_in(user)
        end

        subject { get group_observability_path(group, 'services') }

        it_behaves_like 'redirects to 404'
      end

      context 'when the ENV var is not set' do
        subject(:services_page) { get group_observability_path(group, 'services') }

        before do
          stub_env('O11Y_URL', nil)
        end

        it 'returns 404' do
          services_page

          expect(response).to have_gitlab_http_status(:not_found)
        end
      end

      context 'with a valid path parameter' do
        Groups::ObservabilityController::VALID_PATHS.each do |path|
          context "with path=#{path}" do
            subject(:observability_page) { get group_observability_path(group, path) }

            it 'renders the observability page with the specified path' do
              observability_page

              expect(response).to have_gitlab_http_status(:ok)
              expect(assigns(:data)).to be_a(Groups::ObservabilityController::ObservabilityData)
              expect(assigns(:data).path).to eq(path)
              expect(assigns(:data).o11y_url).to eq('https://o11y.gitlab.com')
              expect(assigns(:data).title).to eq('Observability')
              expect(assigns(:data).auth_tokens).to eq({ 'testToken' => 'value' })
              expect(assigns(:data).color_mode).to eq(Gitlab::ColorModes::APPLICATION_DARK)
            end

            it 'transforms auth token keys to snake case' do
              observability_page

              expect(assigns(:data).to_h[:auth_tokens]).to eq({ 'test_token' => 'value' })
            end

            context 'with color mode' do
              context 'when user has dark mode' do
                let(:user) { create(:user, color_mode_id: Gitlab::ColorModes::APPLICATION_DARK) }

                it 'sets color mode to dark' do
                  observability_page

                  expect(assigns(:data).color_mode).to eq(Gitlab::ColorModes::APPLICATION_DARK)
                end
              end

              context 'when user has light mode' do
                let(:user) { create(:user, color_mode_id: Gitlab::ColorModes::APPLICATION_DEFAULT) }

                it 'sets color mode to light' do
                  observability_page

                  expect(assigns(:data).color_mode).to eq(Gitlab::ColorModes::APPLICATION_DEFAULT)
                end
              end
            end
          end
        end
      end

      context 'with an invalid path parameter' do
        subject { get group_observability_path(group, 'invalid-path') }

        it_behaves_like 'redirects to 404'
      end
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(observability_sass_features: false)
      end

      it_behaves_like 'redirects to 404'
    end

    context 'when user is not authenticated' do
      before do
        stub_feature_flags(observability_sass_features: group)
        sign_out(user)
      end

      it 'redirects to sign in page' do
        observability_page

        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
