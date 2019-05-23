# frozen_string_literal: true

module QA
  context 'Create' do
    describe 'Create a new merge request' do
      before do
        # Open browser and log in
        Runtime::Browser.visit(:gitlab, Page::Main::Login)
        Page::Main::Login.act { sign_in_using_credentials }

        # Create a new project using the API
        @project = Resource::Project.fabricate! do |project|
          project.name = 'project'
        end

        # Setting up strings
        @merge_request_title = 'One merge request to rule them all'
        @merge_request_description = '... to find them, to bring them all, and in the darkness bind them'
      end

      it 'with a basic setup', :smoke do
        # Creating a merge request using the UI
        Resource::MergeRequest.fabricate_via_browser_ui! do |merge_request|
          merge_request.project = @project
          merge_request.title = @merge_request_title
          merge_request.description = @merge_request_description
        end

        # Assert the current page
        expect(page).to have_content(@merge_request_title)
        expect(page).to have_content(@merge_request_description)
        expect(page).to have_content(/Opened just now/)
      end

      it 'with a milestone and label' do
        # Set a gitlab account username
        @gitlab_account_username = "@#{Runtime::User.username}"

        # Create a milestone for the project with the API
        @milestone = Resource::ProjectMilestone.fabricate_via_api! do |milestone|
          milestone.project = @project
          milestone.title = 'milestone'
        end

        # Create a label for the project with the API
        @label = Resource::Label.fabricate_via_api! do |label|
          label.project = @project
          label.title = 'label'
        end

        # Create a merge request using the UI
        Resource::MergeRequest.fabricate_via_browser_ui! do |merge_request|
          merge_request.title = @merge_request_title
          merge_request.description = @merge_request_description
          merge_request.project = @project
          merge_request.milestone = @milestone
          merge_request.assignee = 'me'
          merge_request.labels.push(@label)
        end

        # Assert the created merge request
        Page::MergeRequest::Show.perform do |merge_request|
          expect(merge_request).to have_content(@merge_request_title)
          expect(merge_request).to have_content(@merge_request_description)
          expect(merge_request).to have_content(/Opened just now/)
          expect(merge_request).to have_assignee(@gitlab_account_username)
          expect(merge_request).to have_label(@label.title)
        end

        # Assert the milestone
        Page::Issuable::Sidebar.perform do |sidebar|
          expect(sidebar).to have_milestone(@milestone.title)
        end
      end
    end
  end
end
