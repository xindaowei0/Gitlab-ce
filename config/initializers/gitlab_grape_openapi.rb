# frozen_string_literal: true

Gitlab::GrapeOpenapi.configure do |config|
  config.servers = [
    Gitlab::GrapeOpenapi::Models::Server.new(
      url: "#{Gitlab.config.gitlab.url}/api/v4",
      description: "GitLab REST API"
    )
  ]

  config.security_schemes = {
    bearerAuth: {
      type: 'http',
      scheme: 'bearer'
    },
    oauth2: {
      type: 'oauth2',
      flows: {
        authorizationCode: {
          authorizationUrl: "#{Gitlab.config.gitlab.url}/oauth/authorize",
          tokenUrl: "#{Gitlab.config.gitlab.url}/oauth/token",
          refreshUrl: "#{Gitlab.config.gitlab.url}/oauth/refresh",
          scopes: Gitlab::Auth::API_SCOPES
        }
      }
    }
  }
end
