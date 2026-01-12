# frozen_string_literal: true

module Authn
  module Iam
    class << self
      include Gitlab::Utils::StrongMemoize

      def audience
        Gitlab.config.authn.iam_service.audience
      end
      strong_memoize_attr :audience

      def enabled?
        Gitlab.config.authn.iam_service.enabled
      end

      def issuer
        Gitlab.config.authn.iam_service.url
      end
      strong_memoize_attr :issuer

      def service_url
        Gitlab.config.authn.iam_service.url
      end
      strong_memoize_attr :service_url
    end
  end
end
