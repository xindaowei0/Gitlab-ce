# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Dashboard - Home', :js, feature_category: :notifications do
  let_it_be(:user) { create(:user) }

  before do
    stub_feature_flags(personal_homepage: true)
    sign_in user
  end

  describe 'visiting the /dashboard/home route' do
    it 'shows the "Home" menu item as active' do
      visit home_dashboard_path
      expect(page).to have_css("a[data-track-label='homepage_menu'][aria-current='page']")
    end
  end

  describe 'visiting the root route' do
    context 'when using the default homepage (with flipped mapping)' do
      it 'shows the "Home" menu item as active' do
        visit root_path
        expect(page).to have_css("a[data-track-label='homepage_menu'][aria-current='page']")
      end
    end

    context 'when explicitly setting dashboard to homepage (with flipped mapping)' do
      let_it_be(:user) { create(:user, dashboard: :homepage) }

      it 'shows the "Home" menu item as active (homepage stays homepage)' do
        visit root_path
        expect(page).to have_css("a[data-track-label='homepage_menu'][aria-current='page']")
      end
    end

    context 'when testing self-managed admin onboarding behavior' do
      let_it_be(:admin_user) { create(:user, admin: true) }

      before do
        allow(Gitlab::Saas).to receive(:feature_available?).and_return(false) # Default to false
        allow(Gitlab::Saas).to receive(:feature_available?)
          .with(:gitlab_com_subscriptions).and_return(false)
      end

      context 'when admin has no authorized projects' do
        it 'shows onboarding page instead of personal homepage' do
          sign_out user
          sign_in admin_user
          visit root_path

          expect(page).to have_testid('welcome-title-content')
          expect(page).to have_content("Welcome to GitLab, #{admin_user.first_name}!")
          expect(page).to have_content('Ready to get started with GitLab?')
          expect(page).not_to have_css("a[data-track-label='homepage_menu'][aria-current='page']")

          expect(page).to have_testid('new-project-button')
          expect(page).to have_content('Create a project')
          expect(page).to have_content('Configure GitLab')
        end
      end

      context 'when admin has authorized projects' do
        let_it_be(:project) { create(:project) }

        before_all do
          project.add_developer(admin_user)
        end

        it 'redirects to personal homepage' do
          sign_out user
          sign_in admin_user
          visit root_path

          expect(page).to have_css("a[data-track-label='homepage_menu'][aria-current='page']")
          expect(page).not_to have_testid('welcome-title-content')
          expect(page).to have_content("Today's highlights")
          expect(page).to have_content("Hi, #{admin_user.first_name}")
        end
      end

      context 'when non-admin user visits self-managed instance' do
        it 'always redirects to personal homepage regardless of project count' do
          visit root_path

          expect(page).to have_css("a[data-track-label='homepage_menu'][aria-current='page']")
          expect(page).not_to have_testid('welcome-title-content')
        end
      end
    end
  end
end
