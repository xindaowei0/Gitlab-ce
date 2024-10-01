# frozen_string_literal: true

module Gitlab
  module Ci
    class JobToken
      attr_reader :build

      def initialize(build)
        @build = build
      end

      def to_jwt
        return if Gitlab::CurrentSettings.ci_jwt_signing_key.blank?

        key = OpenSSL::PKey::RSA.new(Gitlab::CurrentSettings.ci_jwt_signing_key)
        ::Authz::Token.jwt(subject: build, key: key)
      end

      class << self
        def find(jwt)
          return if Gitlab::CurrentSettings.ci_jwt_signing_key.blank?

          key = OpenSSL::PKey::RSA.new(Gitlab::CurrentSettings.ci_jwt_signing_key)
          Authz::Token.new(jwt, key.public_key).tap do |token|
            token.subject(expected_type: ::Ci::Build)
          end
        rescue StandardError => error
          Gitlab::ErrorTracking.track_exception(error)
          nil
        end
      end
    end
  end
end

Gitlab::Ci::JobToken.prepend_mod_with('Gitlab::Ci::JobToken')
