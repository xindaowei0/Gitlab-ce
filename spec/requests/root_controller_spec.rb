# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RootController, feature_category: :onboarding do
  let_it_be(:user) { create(:user, dashboard: 'homepage') }

  before do
    user.dashboard = 'homepage'
    stub_feature_flags(personal_homepage: true)
    sign_in(user)
  end

  describe 'GET /' do
    it 'renders the homepage dashboard with the hydration data' do
      get root_url

      expect(response).to have_gitlab_http_status(:ok)
      expect(response.body).to include("/dashboard/merge_requests?reviewer_username=#{user.username}")
      expect(response.body).to include("/dashboard/merge_requests?assignee_username=#{user.username}")
    end
  end
end
