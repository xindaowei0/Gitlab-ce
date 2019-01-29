# frozen_string_literal: true

module QA
  # context 'Manage', :orchestrated, :oauth do
  context 'Manage' do
    describe 'OAuth login' do
      it 'User logs in to gitlab with github oauth' do
        Runtime::Browser.visit(:gitlab, Page::Main::Login)

        Page::Main::Login.act { sign_in_with_github }

        Vendor::Github::Page::Login.act { login }

        expect(page).to have_content('Welcome to GitLab')
      end
    end
  end
end
