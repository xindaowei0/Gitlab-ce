# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'admin/application_settings/network.html.haml', feature_category: :groups_and_projects do
  let_it_be(:admin) { build_stubbed(:admin) }
  let_it_be(:application_setting) { build(:application_setting) }

  before do
    assign(:application_setting, application_setting)
    allow(view).to receive(:current_user) { admin }
  end

  context 'for Git HTTP rate limit' do
    it 'renders the `git_http_rate_limit_unauthenticated` field' do
      render

      expect(rendered).to have_field('application_setting_throttle_unauthenticated_git_http_enabled')
      expect(rendered).to have_field('application_setting_throttle_unauthenticated_git_http_requests_per_period')
      expect(rendered).to have_field('application_setting_throttle_unauthenticated_git_http_period_in_seconds')
    end
  end

  context 'for Projects API rate limits' do
    it 'renders the `projects_api_rate_limit_unauthenticated` field' do
      render

      expect(rendered).to have_field('application_setting_projects_api_rate_limit_unauthenticated')
      expect(rendered).to have_field('application_setting_projects_api_limit')
      expect(rendered).to have_field('application_setting_project_api_limit')
      expect(rendered).to have_field('application_setting_user_projects_api_limit')
      expect(rendered).to have_field('application_setting_user_contributed_projects_api_limit')
      expect(rendered).to have_field('application_setting_user_starred_projects_api_limit')
    end
  end

  context 'for Groups API rate limits' do
    it 'renders the `projects_api_rate_limit_unauthenticated` field' do
      render

      expect(rendered).to have_field('application_setting_groups_api_limit')
      expect(rendered).to have_field('application_setting_group_api_limit')
      expect(rendered).to have_field('application_setting_group_projects_api_limit')
    end
  end

  context 'for Members API rate limit' do
    it 'renders the `members_delete_limit` field' do
      render

      expect(rendered).to have_field('application_setting_members_delete_limit')
    end
  end

  context 'for Observability backend settings' do
    context 'when licensed' do
      before do
        stub_licensed_features(observability: true)
      end

      context 'when flag enabled' do
        it 'renders the field correctly' do
          render

          expect(rendered).to have_field('application_setting_observability_backend_ssl_verification_enabled')
        end
      end

      context 'when flag disabled' do
        before do
          stub_feature_flags(observability_backend: false)
        end

        it 'does not render the field' do
          render

          expect(rendered).not_to have_field('application_setting_observability_backend_ssl_verification_enabled')
        end
      end
    end

    context 'when not licensed' do
      before do
        stub_licensed_features(observability: false)
      end

      context 'when flag enabled' do
        it 'does not render the field' do
          render

          expect(rendered).not_to have_field('application_setting_observability_backend_ssl_verification_enabled')
        end
      end

      context 'when flag disabled' do
        before do
          stub_feature_flags(observability_backend: false)
        end

        it 'does not render the field' do
          render

          expect(rendered).not_to have_field('application_setting_observability_backend_ssl_verification_enabled')
        end
      end
    end
  end
end
