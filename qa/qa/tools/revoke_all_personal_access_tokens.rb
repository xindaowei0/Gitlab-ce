require_relative '../../qa'

# This script revokes all personal access tokens with the name of 'api-test-token' on the environment specified by GITLAB_ADDRESS
# Provide these as environment variables: GITLAB_USERNAME, GITLAB_PASSWORD and GITLAB_ADDRESS
# Then run with `ruby revoke_all_personal_access_tokens.rb`

module QA
  module RevokeAllPersonalAccessTokens
    raise ArgumentError, "Please provide GITLAB_USERNAME" unless ENV['GITLAB_USERNAME']
    raise ArgumentError, "Please provide GITLAB_PASSWORD" unless ENV['GITLAB_PASSWORD']
    raise ArgumentError, "Please provide GITLAB_ADDRESS" unless ENV['GITLAB_ADDRESS']

    Runtime::Browser.visit(ENV['GITLAB_ADDRESS'], Page::Main::Login)
    Page::Main::Login.perform(&:sign_in_using_credentials)
    Page::Main::Menu.perform(&:go_to_profile_settings)
    Page::Profile::Menu.perform(&:click_access_tokens)

    Page::Profile::PersonalAccessTokens.perform do |page|
      page.revoke_first_token_with_name('api-test-token') while page.has_token_row_for_name?('api-test-token')
    end
  end
end
