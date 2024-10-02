# frozen_string_literal: true

module Authz
  class Token
    attr_reader :payload, :subject

    def initialize(token, public_key)
      @payload, _header = ::JSONWebToken::RSAToken.decode(token, public_key)
    end

    def set_subject(expected_type:)
      @subject = GitlabSchema.parse_gid(payload['sub'], expected_type: expected_type)&.find
    end

    class << self
      def encode(
        subject:,
        key:,
        expire_time: nil,
        issuer: Gitlab.config.gitlab.url,
        audience: Gitlab.config.gitlab.url
      )
        token = ::JSONWebToken::Token.new
        token.issuer = issuer
        token.subject = subject.to_global_id&.to_s
        token.audience = audience
        token.expire_time = expire_time if expire_time
        token[:version] = '0.1.0'

        ::JSONWebToken::RSAToken.encode(
          token.payload,
          key,
          key.public_key.to_jwk[:kid]
        )
      end
    end
  end
end
