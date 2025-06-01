# frozen_string_literal: true

module InternalEventsCli
  module Text
    module AiSuggestor
      AI_INTRO = <<~TEXT
  This feature will analyze your merge request or local changes to suggest events
  that should be tracked for analytics.

  The AI will look for:
  - New user-facing functionality (forms, buttons, toggles)
  - New controller methods or API endpoints
  - New GraphQL mutations or resolvers
  - Other meaningful user interactions
      TEXT

      MR_URL_HELP = <<~TEXT
        Enter a GitLab merge request URL to analyze
        Example: https://gitlab.com/gitlab-org/gitlab/-/merge_requests/12345
      TEXT

      SUGGESTIONS_INTRO = <<~TEXT
        Based on the code changes, here are some event tracking suggestions:
      TEXT

      API_KEY_ERROR = <<~TEXT
        Unable to authenticate with Anthropic API. Please check your API key.
      TEXT

      GITLAB_TOKEN_ERROR = <<~TEXT
        Unable to authenticate with GitLab API. Please check your personal access token.
      TEXT

      MR_NOT_FOUND_ERROR = <<~TEXT
        Merge request not found. Please check the URL.
      TEXT

      LOCAL_CHANGES_HELP = <<~TEXT
  This will analyze uncommitted changes in your local Git repository.
  Make sure you have staged or unstaged changes before proceeding.
      TEXT
    end
  end
end
