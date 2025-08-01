# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Home - Recently viewed', :js, feature_category: :notifications do
  let_it_be(:user) { create(:user) }

  before do
    stub_feature_flags(personal_homepage: true)
    sign_in user
  end

  context 'with no recently viewed items' do
    it 'shows a message explaining the widget' do
      visit home_dashboard_path
      expect(page).to have_content("Issues and merge requests you visit will appear here.")
    end
  end

  context 'with recently viewed items', :clean_gitlab_redis_shared_state do
    let(:project) { create(:project) }
    let!(:merge_request) { create(:merge_request, source_project: project) }
    let!(:other_merge_request) { create(:merge_request) }

    before do
      project.add_developer(user)
      visit merge_request_path(merge_request)
    end

    it 'shows only the recently viewed item' do
      visit home_dashboard_path
      wait_for_requests

      expect(page).to have_content('Recently viewed')
      expect(page).to have_link(merge_request.title, href: /#{merge_request_path(merge_request)}/)
      expect(page).not_to have_link(other_merge_request.title)
    end
  end
end
