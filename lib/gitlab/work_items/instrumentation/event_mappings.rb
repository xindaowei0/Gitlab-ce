# frozen_string_literal: true

module Gitlab
  module WorkItems
    module Instrumentation
      module EventMappings
        include EventActions

        ATTRIBUTE_MAPPINGS = [
          { event: EventActions::TITLE_UPDATE, key: 'title' },
          { event: EventActions::DESCRIPTION_UPDATE, key: 'description' },
          { event: EventActions::MILESTONE_UPDATE, key: 'milestone_id' },
          { event: EventActions::WEIGHT_UPDATE, key: 'weight' },
          { event: EventActions::ITERATION_UPDATE, key: 'sprint_id' },
          { event: EventActions::HEALTH_STATUS_UPDATE, key: 'health_status' },
          { event: EventActions::START_DATE_UPDATE, key: 'start_date' },
          { event: EventActions::DUE_DATE_UPDATE, key: 'due_date' },
          { event: EventActions::TIME_ESTIMATE_UPDATE, key: 'time_estimate' },
          {
            event: ->(change) {
              _old_value, new_value = change
              new_value ? EventActions::LOCK : EventActions::UNLOCK
            },
            key: 'discussion_locked'
          }
        ].freeze

        ASSOCIATION_MAPPINGS = [
          {
            event: EventActions::ASSIGNEES_UPDATE,
            key: :assignees,
            compare: ->(old, new) { old != new }
          },
          {
            event: EventActions::CONFIDENTIALITY_ENABLE,
            key: :confidential,
            compare: ->(old_value, new_value) { old_value == false && new_value == true }
          },
          {
            event: EventActions::CONFIDENTIALITY_DISABLE,
            key: :confidential,
            compare: ->(old_value, new_value) { old_value == true && new_value == false }
          },
          {
            event: EventActions::LABELS_UPDATE,
            key: :labels,
            compare: ->(old, new) { old != new }
          },
          {
            event: EventActions::TIME_SPENT_UPDATE,
            key: :total_time_spent,
            compare: ->(old, new) { old != new }
          },
          {
            event: EventActions::MARKED_AS_DUPLICATE,
            key: :status,
            compare: ->(old, new) {
              old_name = old&.name
              new_name = new&.name
              old_name != 'Duplicate' && new_name == 'Duplicate'
            },
            accessor: ->(work_item) { work_item.current_status&.status }
          }
        ].freeze
      end
    end
  end
end
