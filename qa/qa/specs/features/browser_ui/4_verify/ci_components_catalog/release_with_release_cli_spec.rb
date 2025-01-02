# frozen_string_literal: true

module QA
  RSpec.describe 'Verify', :runner, product_group: :pipeline_authoring, feature_flag: {
    name: :ci_release_cli_catalog_publish_option
  } do
    describe 'CI catalog release with release-cli', :skip_live_env do
      let(:executor) { "qa-runner-#{Faker::Alphanumeric.alphanumeric(number: 8)}" }
      # let(:executor) { 'docker' }

      let!(:project) do
        create(:project, :with_readme, name: 'component-project', description: 'This is a project with CI component.')
      end

      let!(:milestone1) { create(:project_milestone, project: project, title: 'v1.0') }
      let!(:milestone2) { create(:project_milestone, project: project, title: 'v2.0') }

      let!(:runner) { create(:project_runner, project: project, name: executor, tags: [executor]) }

      before do
        Runtime::Feature.disable(:ci_release_cli_catalog_publish_option)

        Flow::Login.sign_in

        Flow::Project.enable_catalog_resource_feature(project)
        setup_component(project)
        project.create_repository_tag('1.0.0')

        project.visit!
      end

      after do
        runner.remove_via_api!
      end

      it 'creates a release using release-cli' do
        Flow::Pipeline.visit_latest_pipeline

        Page::Project::Pipeline::Show.perform do |show|
          Support::Waiter.wait_until { show.has_passed? }

          expect(show).to have_job('create-release-with-existing-tag')
          show.click_job('create-release-with-existing-tag')
        end

        Page::Project::Job::Show.perform do |show|
          expect(show.output).to have_content('release created successfully!')
          expect(show.output).to have_content('Tag: 1.0.0')
          expect(show.output).to have_content('Name: 1.0.0')
          expect(show.output).to have_content('Description: A long description of the release')

          # release = project.releases.find_by(tag: '1.0.0')

          # expect(release).to have_attributes(
          #   tag: '1.0.0',
          #   name: '1.0.0',
          #   description: 'A long description of the release'
          # )

          # catalog_resource_version = release.catalog_resource_version

          # expect(catalog_resource_version).to have_attributes(
          #   semver_major: 1,
          #   semver_minor: 0,
          #   semver_patch: 0
          # )

          # component = catalog_resource_version.components.first

          # expect(component).to have_attributes(
          #   name: 'component-project',
          #   spec: {
          #     inputs: {
          #       'scanner-output' => 'json'
          #     }
          #   }
          # )
        end

        Flow::Pipeline.visit_latest_pipeline

        Page::Project::Pipeline::Show.perform do |show|
          Support::Waiter.wait_until { show.has_passed? }

          expect(show).to have_job('create-release-with-new-tag-filled-with-information')
          show.click_job('create-release-with-new-tag-filled-with-information')
        end

        Page::Project::Job::Show.perform do |show|
          expect(show.output).to have_content('release created successfully!')
          expect(show.output).to have_content('Tag: v9.0.2')
          expect(show.output).to have_content('Name: new release v9.0.2')
          expect(show.output).to have_content('Description: A long description of the release')
          expect(show.output).to have_content('Released At: 2026-01-01 00:00:00 +0000 UTC')
          expect(show.output).to have_content('Asset::Link::Name: Download link')
          expect(show.output).to have_content('Asset::Link::URL: https://gitlab-runner-downloads.s3.amazonaws.com/v16.9.0-rc2/binaries/gitlab-runner-linux-amd64')
          expect(show.output).to have_content('Milestone: v1.0 -')
          expect(show.output).to have_content('Milestone: v2.0 -')

          # release = project.releases.find_by(tag: 'v9.0.2')

          # expect(release).to have_attributes(
          #   tag: 'v9.0.2',
          #   name: 'new release v9.0.2',
          #   description: 'A long description of the release',
          #   released_at: '2026-01-01 00:00:00 +0000 UTC'
          # )

          # expect(release.links.first).to have_attributes(
          #   name: 'Download link',
          #   url: 'https://gitlab-runner-downloads.s3.amazonaws.com/v16.9.0-rc2/binaries/gitlab-runner-linux-amd64',
          #   filepath: '/binaries/gitlab-runner-linux-amd64',
          #   link_type: 'other'
          # )
          # expect(release.milestones.pluck(:title)).to contain_exactly('v1.0', 'v2.0')

          # catalog_resource_version = release.catalog_resource_version

          # expect(catalog_resource_version).to have_attributes(
          #   semver_major: 9,
          #   semver_minor: 0,
          #   semver_patch: 2
          # )

          # component = catalog_resource_version.components.first

          # expect(component).to have_attributes(
          #   name: 'component-project',
          #   spec: {
          #     inputs: {
          #       'scanner-output' => 'json'
          #     }
          #   }
          # )
        end
      end

      private

      def setup_component(project)
        create(:commit, project: project, commit_message: 'Add .gitlab-ci.yml and component', actions: [
          {
            action: 'create',
            file_path: '.gitlab-ci.yml',
            content: <<~YAML
              workflow:
                rules:
                  - if: $CI_COMMIT_TAG != "v9.0.2" # to prevent creating a new pipeline because of the tag created in the test

              default:
                tags: ["#{executor}"]

              create-release-with-existing-tag:
                image: registry.gitlab.com/gitlab-org/release-cli:latest
                script:
                  - echo "Creating release $CI_COMMIT_TAG"
                rules:
                  - if: $CI_COMMIT_TAG
                release:
                  tag_name: $CI_COMMIT_TAG
                  description: "A long description of the release"

              create-release-with-new-tag-filled-with-information:
                image: registry.gitlab.com/gitlab-org/release-cli:latest
                script:
                  - echo "Creating release $CI_COMMIT_TAG"
                rules:
                  - if: $CI_COMMIT_TAG
                release:
                  name: "new release v9.0.2"
                  description: "A long description of the release"
                  tag_name: v9.0.2
                  tag_message: a new tag
                  ref: $CI_COMMIT_TAG
                  milestones: ["v1.0", "v2.0"]
                  released_at: "2026-01-01T00:00:00Z"
                  assets:
                    links:
                      - name: "Download link"
                        url: "https://gitlab-runner-downloads.s3.amazonaws.com/v16.9.0-rc2/binaries/gitlab-runner-linux-amd64"
                        filepath: "/binaries/gitlab-runner-linux-amd64"
                        link_type: "other"
            YAML
          },
          {
            action: 'create',
            file_path: 'templates/new_component.yml',
            content: <<~YAML
              spec:
                inputs:
                  scanner-output:
                    default: json
              ---
              my-scanner:
                script: my-scan --output $[[ inputs.scanner-output ]]
            YAML
          }
        ])
      end
    end
  end
end
