# frozen_string_literal: true

module Gitlab
  module Ci
    class BaseJwt < ::JSONWebToken::Project::BaseJwt
      extend ::Gitlab::Utils::Override

      NoSigningKeyError = Class.new(StandardError)

      def initialize(project:, user:)
        super(project: project, user: user, key_file: nil)
      end

      private

      override :key_data
      def key_data
        @key_data ||= begin
          key_data = Gitlab::CurrentSettings.ci_jwt_signing_key

          raise NoSigningKeyError unless key_data

          key_data
        end
      end

      override :kid
      def kid
        public_key.to_jwk[:kid]
      end
    end
  end
end
