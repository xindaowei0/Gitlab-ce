# frozen_string_literal: true

module Authz
  class Token
    attr_reader :headers, :body

    def initialize(token, public_key)
      @body, @headers = ::JSONWebToken::RSAToken.decode(token, public_key)
    end

    def subject(ctx = {})
      GitlabSchema.parse_gid(body['sub'], ctx)&.find
    end

    def store_in(storage, user)
      return if user.blank?

      storage[self.class.cache_key_for(user)] = self
    end

    class << self
      def provided?(user)
        return false unless Feature.enabled?(:limited_ci_job_token, user)

        from(Gitlab::SafeRequestStore, user).present?
      end

      def encode(
        subject:,
        key:,
        issuer: Gitlab.config.gitlab.url,
        audience: Gitlab.config.gitlab.url
      )
        token = ::JSONWebToken::RSAToken.new
        token.issuer = issuer
        token.subject = subject.to_global_id&.to_s
        token.audience = audience
        token[:version] = "0.1.0"

        ::JSONWebToken::RSAToken.encode(
          token.payload,
          key,
          key.public_key.to_jwk[:kid]
        )
      end

      def from(storage, user)
        return if user.blank?

        storage[cache_key_for(user)]
      end

      def cache_key_for(user)
        return if user.blank?

        "authz:users:#{user.id}:token"
      end
    end
  end
end
