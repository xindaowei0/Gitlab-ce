# frozen_string_literal: true

module QA
  RSpec.describe 'Software Supply Chain Security' do
    describe 'Personal access token', :smoke, product_group: :authentication do
      let(:personal_access_token) do
        QA::Resource::PersonalAccessToken.fabricate_via_browser_ui! do |resource|
          resource.username = Runtime::User::Store.test_user.username
          resource.password = Runtime::User::Store.test_user.password
        end
      end

      it(
        'can be created via the UI',
        testcase: 'https://gitlab.com/gitlab-org/gitlab/-/quality/test_cases/551748'
      ) do
        expect(personal_access_token.token).not_to be_nil
      end
    end
  end
end
