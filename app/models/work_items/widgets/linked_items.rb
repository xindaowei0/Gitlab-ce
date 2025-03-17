# frozen_string_literal: true

module WorkItems
  module Widgets
    class LinkedItems < Base
      delegate :linked_work_items, to: :work_item

      class << self
        def quick_action_commands
          %i[blocks blocked_by relate unlink]
        end

        def sorting_keys
          {
            blocking_items_asc: {
              description: 'Blocking items count by ascending order.'
            },
            blocking_items_desc: {
              description: 'Blocking items count by descending order.'
            }
          }
        end
      end
    end
  end
end
