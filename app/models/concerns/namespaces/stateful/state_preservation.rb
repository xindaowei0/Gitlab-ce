# frozen_string_literal: true

module Namespaces
  module Stateful
    module StatePreservation
      # Maps preserve events to their corresponding restore events
      STATE_MEMORY_CONFIG = {
        schedule_deletion: :cancel_deletion
      }.freeze

      private

      def handle_state_preservation(transition)
        preserve_event = preserve_event_for(transition.event)

        if preserve_previous_state?(transition.event)
          save_preserved_state(transition.event, transition.from_name)
        elsif preserve_event
          clear_preserved_state(preserve_event)
        end
      end

      def preserve_previous_state?(event)
        STATE_MEMORY_CONFIG.key?(event)
      end

      def preserved_state(event)
        state_metadata.dig('preserved_states', event.to_s)&.to_sym
      end

      def should_restore_to?(event, target_state)
        preserved_state(event) == target_state
      end

      def preserve_event_for(restore_event)
        STATE_MEMORY_CONFIG.key(restore_event)
      end

      def restore_to_archived?
        preserve_event = preserve_event_for(:cancel_deletion)
        should_restore_to?(preserve_event, :archived)
      end

      def save_preserved_state(event, state_name)
        state_metadata['preserved_states'] ||= {}
        state_metadata['preserved_states'][event.to_s] = state_name.to_s
      end

      def clear_preserved_state(event)
        return unless state_metadata['preserved_states']

        state_metadata['preserved_states'].delete(event.to_s)
        state_metadata.delete('preserved_states') if state_metadata['preserved_states'].empty?
      end
    end
  end
end
