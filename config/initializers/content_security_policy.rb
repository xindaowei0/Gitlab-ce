# frozen_string_literal: true

# This registers the HAML filter, which is needed by gettext to work.
# The Hamlit filter is used by Rails.
::Haml::Filters::SecureJavascript # rubocop:disable Lint/Void

if Settings.gitlab.content_security_policy_enabled
  Rails.application.config.content_security_policy do |policy|
    loader = ::Gitlab::ContentSecurityPolicy::ConfigLoader.new
    loader.load(policy)
  end

  Rails.application.config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }

  Gitlab::Application.configure do |config|
    config.middleware.use ::Gitlab::Middleware::ContentSecurityPolicyNonce
  end
end
