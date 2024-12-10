# frozen_string_literal: true

module Gitlab
  module Ci
    module EnvironmentVariablesHelper
      def expanded_environment_name(environment:, variables_provider:)
        return unless environment.present?

        ExpandVariables.expand(environment, -> { variables_provider.call })
      end

      def expanded_kubernetes_namespace(environment:, kubernetes_options:, variables_provider:)
        return unless environment.present?

        namespace = kubernetes_options&.dig(:kubernetes, :namespace)
        return unless namespace.present?

        ExpandVariables.expand(namespace, -> { variables_provider.call })
      end
    end
  end
end
