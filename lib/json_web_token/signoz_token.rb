# frozen_string_literal: true

require 'jwt'
require 'net/http'
require 'json'

# rubocop:disable Gitlab/BoundedContexts -- Shared ownership
module JSONWebToken
  class SignozToken
    SIGNOZ_API_URL = ENV['SIGNOZ_API_URL'] ||
      (Rails.env.development? || Rails.env.test? ? 'http://localhost:8080' : nil)

    def self.generate_tokens
      raise "SIGNOZ_API_URL is not set" if SIGNOZ_API_URL.nil?

      login_uri = URI("#{SIGNOZ_API_URL}/api/v1/login")
      http = Net::HTTP.new(login_uri.host, login_uri.port)
      http.use_ssl = login_uri.scheme == 'https'

      request = Net::HTTP::Post.new(login_uri.path, 'Content-Type' => 'application/json')
      request.body = {
        email: ENV['SIGNOZ_EMAIL'],
        password: ENV['SIGNOZ_PASSWORD']
      }.to_json

      begin
        response = http.request(request)
      rescue *Gitlab::HTTP::HTTP_ERRORS => e
        Gitlab::ErrorTracking.log_exception(e)
        return {}
      end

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
