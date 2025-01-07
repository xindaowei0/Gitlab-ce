# frozen_string_literal: true

module QA
  RSpec.describe 'Verify', :runner, product_group: :runner do
    describe 'Runner registration' do
      let(:executor) { "qa-runner-#{SecureRandom.hex(6)}" }
      let!(:runner) { create(:project_runner, name: executor, tags: [executor]) }
      let!(:runner_managers) { create_list(:runner_manager, 2, runner: runner) }

      after do
        runner.remove_via_api!
      end

      it 'user registers a new project runner',
        testcase: 'https://gitlab.com/gitlab-org/gitlab/-/quality/test_cases/348025' do
        Flow::Login.sign_in

        runner.project.visit!

        Page::Project::Menu.perform(&:go_to_ci_cd_settings)
        Page::Project::Settings::CiCd.perform do |settings|
          settings.expand_runners_settings do |page|
            expect(page).to have_content(executor)
            expect(page).to have_online_runner
          end
        end
        create_commit

        Flow::Pipeline.wait_for_pipeline_creation_via_api(project: runner.project)
        Flow::Pipeline.wait_for_latest_pipeline_to_have_status(project: runner.project, status: 'success', wait: 60)
      end

      def create_commit
        create(:commit, project: runner.project, commit_message: 'Add .gitlab-ci.yml', actions: [
          {
            action: 'create',
            file_path: '.gitlab-ci.yml',
            content: <<~YAML
              job:
                tags:
                  - #{executor}
                script: echo "test that the runner is registered job"
            YAML
          }
        ])
      end
    end
  end
end
