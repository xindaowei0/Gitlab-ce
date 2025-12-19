# frozen_string_literal: true

module Namespaces
  module Stateful
    # Utility methods for extracting data from transitions
    module TransitionContext
      private

      def transition_args(transition)
        transition.args.first || {}
      end

      def current_user(transition)
        transition_args(transition)[:current_user]
      end

      def transition_correlation_id(transition)
        transition_args(transition)[:correlation_id] || Labkit::Correlation::CorrelationId.current_id
      end
    end
  end
end
