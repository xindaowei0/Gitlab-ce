# frozen_string_literal: true

module Gitlab
  module WorkItems
    module Instrumentation
      class TrackingService
        include Gitlab::InternalEventsTracking
        include EventActions
        include EventMappings

        def initialize(work_item:, current_user:, event: nil, old_associations: nil)
          raise ArgumentError unless valid_params?(work_item, current_user, event, old_associations)

          @work_item = work_item
          @current_user = current_user
          @event = event
          @old_associations = old_associations
        end

        def execute
          if @event
            track_internal_event(@event, **event_properties)
          else
            events_to_track.each { |event_name| track_internal_event(event_name, **event_properties) }
          end
        end

        private

        def events_to_track
          events = []

          ATTRIBUTE_MAPPINGS.each do |mapping|
            change = @work_item.previous_changes[mapping[:key]]
            next unless change

            event = mapping[:event]
            if event.respond_to?(:call)
              event_name = event.call(change)
              events << event_name if event_name
            else
              events << event
            end
          end

          ASSOCIATION_MAPPINGS.each do |mapping|
            next unless @old_associations.key?(mapping[:key])

            old_value = @old_associations[mapping[:key]]
            # rubocop:disable GitlabSecurity/PublicSend -- model attribute, not user input
            new_value = if mapping[:accessor]
                          mapping[:accessor].call(@work_item)
                        else
                          @work_item.public_send(mapping[:key])
                        end
            # rubocop:enable GitlabSecurity/PublicSend

            events << mapping[:event] if mapping[:compare].call(old_value, new_value)
          end

          events
        end

        def event_properties
          {
            user: @current_user,
            namespace: @work_item.project&.project_namespace || @work_item.namespace,
            project: @work_item.project,
            additional_properties: {
              label: @work_item.work_item_type.name,
              property: @work_item.namespace.user_role(@current_user)
            }
          }
        end

        def valid_params?(work_item, current_user, event, old_associations)
          return false unless work_item.is_a?(Issue)
          return false unless current_user.is_a?(User)
          return false if event && !EventActions.valid_event?(event)
          return false if event && old_associations
          return false if !event && !old_associations

          true
        end
      end
    end
  end
end
