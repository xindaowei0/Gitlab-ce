# frozen_string_literal: true

module Gitlab
  module Audit
    module ScopeValidation
      PERMITTED_SCOPE_CLASSES = ['Project', 'Group', 'User', 'Gitlab::Audit::InstanceScope'].freeze

      private

      def validate_scope!(scope)
        return unless Feature.enabled?(:validate_audit_scope, :instance)

        scope_class = scope.class.name
        return if self.class::PERMITTED_SCOPE_CLASSES.include?(scope_class)

        raise ArgumentError, build_scope_error_message(scope_class)
      end

      def build_scope_error_message(scope_class)
        permitted_classes = self.class::PERMITTED_SCOPE_CLASSES.join(', ')
        "Invalid scope class: #{scope_class}. Must be one of: #{permitted_classes}"
      end
    end
  end
end
