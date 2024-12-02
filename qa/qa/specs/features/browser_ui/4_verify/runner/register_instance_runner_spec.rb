# frozen_string_literal: true

module QA
  RSpec.describe 'Verify', :runner, product_group: :runner do
    describe 'Instance runner registration' do
      before do
        Flow::Login.sign_in_as_admin
      end

      let(:executor) { "qa-runner-#{SecureRandom.hex(6)}" }
      let!(:runner) { create(:instance_runner, name: executor) }

      after do
        runner.remove_via_api!
      end

      it(
        'user registers a new instance runner', :blocking,
        testcase: 'https://gitlab.com/gitlab-org/gitlab/-/quality/test_cases/TODO'
      ) do
        pending("TODO: Visit admin runners page app/assets/javascripts/ci/runner/admin_runners/admin_runners_app.vue")
        # Runtime::Browser.visit(:gitlab, EE::Page::Admin::Dashboard)
        #
        # Page::Project::Menu.perform(&:go_to_ci_cd_settings)
        # Page::Project::Settings::CiCd.perform do |settings|
        #   settings.expand_runners_settings do |page|
        #     expect(page).to have_content(executor)
        #     expect(page).to have_online_runner
        #   end
        # end
      end
    end
  end
end
