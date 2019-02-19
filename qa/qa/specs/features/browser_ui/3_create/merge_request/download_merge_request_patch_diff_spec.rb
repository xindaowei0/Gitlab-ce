# frozen_string_literal: true

module QA
  context 'Create' do
    describe 'Download merge request patch and diff' do
      before(:context) do
        gitlab_account_username = "@#{Runtime::User.username}"

        Runtime::Browser.visit(:gitlab, Page::Main::Login)
        Page::Main::Login.act { sign_in_using_credentials }

        current_project = Resource::Project.fabricate! do |project|
          project.name = 'project-with-merge-request'
        end

        project_merge_request = Resource::MergeRequest.fabricate! do |merge_request|
          merge_request.title = 'This is a merge request'
          merge_request.description = 'For downloading patches and diffs'
          merge_request.project = current_project
          merge_request.assignee = 'me'
        end
        @merge_request = project_merge_request

        Page::MergeRequest::Show.perform do |merge_request|
          expect(merge_request).to have_content('This is a merge request')
          expect(merge_request).to have_content('For downloading patches and diffs')
          expect(merge_request).to have_content(/Opened [\w\s]+ ago/)
          expect(merge_request).to have_assignee(gitlab_account_username)
        end
      end

      it 'user views download merge request email patches' do
        @merge_request.visit!
        Page::MergeRequest::Show.perform(&:download_email_patches)
        expect(page.text).to start_with('From')
        expect(page).to have_content('Subject: [PATCH] This is a test commit')
        expect(page).to have_content('diff --git a/added_file.txt b/added_file.txt')
      end

      it 'user views download merge request plain diff' do
        @merge_request.visit!
        Page::MergeRequest::Show.perform(&:download_plain_diff)
        expect(page.text).to start_with('diff --git a/added_file.txt b/added_file.txt')
        expect(page).to have_content('+File Added')
      end
    end
  end
end
