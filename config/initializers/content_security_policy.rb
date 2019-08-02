# frozen_string_literal: true

if Settings.gitlab.content_security_policy.enabled
  Rails.application.config.content_security_policy do |policy|
    loader = ::Gitlab::ContentSecurityPolicy::ConfigLoader.new
    loader.load(policy)
  end

  Rails.application.config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }

  Gitlab::Application.configure do |config|
    config.middleware.use ::Gitlab::Middleware::ContentSecurityPolicyNonce
  end
end
