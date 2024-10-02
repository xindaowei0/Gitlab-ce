# frozen_string_literal: true

module Gitlab
  module Ci
    class JobToken
      def initialize(build)
        @build = build
      end

      def to_jwt
        return unless self.class.key

        expire_time = Time.current + build.metadata.timeout
        ::Authz::Token.encode(subject: build, key: self.class.key, expire_time: expire_time)
      end

      class << self
        include Gitlab::Utils::StrongMemoize

        def find(jwt)
          return unless key

          ::Authz::Token.new(jwt, key.public_key).tap do |token|
            token.set_subject(expected_type: ::Ci::Build)
          end
        rescue StandardError => error
          Gitlab::ErrorTracking.track_exception(error)
          nil
        end

        def key
          signing_key = Gitlab::CurrentSettings.ci_jwt_signing_key
          OpenSSL::PKey::RSA.new(signing_key) if signing_key
        end
        strong_memoize_attr :key
      end

      private

      attr_reader :build
    end
  end
end
