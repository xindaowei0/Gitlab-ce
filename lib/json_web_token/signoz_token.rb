# frozen_string_literal: true

# TODO: update this to match Token

require 'jwt'
require 'net/http'
require 'json'

# rubocop:disable Gitlab/BoundedContexts -- Shared ownership
module JSONWebToken
  class SignozToken
    SIGNOZ_API_URL = ENV['SIGNOZ_API_URL'] || 'http://localhost:8080/api/v1'

    def self.generate_tokens
      uri = URI("#{SIGNOZ_API_URL}/login")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'

      request = Net::HTTP::Post.new(uri.path, 'Content-Type' => 'application/json')
      request.body = {
        email: Settings.gitlab['signoz_email'],
        password: Settings.gitlab['signoz_password']
      }.to_json

      response = http.request(request)

      return {} unless response.code.to_i == 200

      data = Gitlab::Json.parse(response.body)

      {
        userId: data['userId'],
        accessJwt: data['accessJwt'],
        refreshJwt: data['refreshJwt']
      }
    end
  end
end
# rubocop:enable Gitlab/BoundedContexts -- Shared ownership
