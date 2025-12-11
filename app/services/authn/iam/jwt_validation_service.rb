# frozen_string_literal: true

module Authn
  module Iam
    class JwtValidationService
      def self.enabled?(user = nil)
        Feature.enabled?(:iam_svc_oauth, user) && Gitlab.config.iam_auth_service.enabled
      end
    end
  end
end
