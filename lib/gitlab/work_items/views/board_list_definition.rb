module Gitlab
  module WorkItems
    module Views
      class BoardListDefinition
        def initialize(list)
          @list = list
        end

        def add_mutation_params
          case list.list_type
          when "label"
            [{
              widget_key_path: 'labels_widget'.camelize(:lower),
              value: {
                type: "label",
                add_label_ids: [list.label.id],
                remove_label_ids: nil
              }
            }]
          when "closed"
            [{
              widget_key_path: 'state_event'.camelize(:lower),
              value: {
                type: "state",
                state: "CLOSE",
              }
            }]
          when "backlog"
            [{
              widget_key_path: 'state_event'.camelize(:lower),
              value: {
                type: "state",
                state: "REOPEN"
              }
            }]
          end
        end

        def remove_mutation_params
          case list.list_type
          when "label"
            [{
              widget_key_path: 'labels_widget.remove_label_ids'.camelize(:lower),
              value: {
                type: "label",
                remove_label_ids: [list.label.id]
              },
            }]
          when "closed"
            [{
              type: "state",
              widget_key_path: 'state_event'.camelize(:lower),
              value: {
                type: "label",
                state: "CLOSED"
              },
            }]
          end
        end

        def grouped_by
          case list.list_type
          when "label"
            {
              type: "label",
              label: list.label
            }
          when "backlog"
            {
              type: "state",
              state: "opened"
            }
          when "closed"
            {
              type: "state",
              state: "closed"
            }
          end
        end

        def relative_position
          list.position || 0
        end

        def max_issue_count
          list.max_issue_count
        end

        def max_issue_weight
          list.max_issue_weight
        end

        private

        attr_reader :list
      end
    end
  end
end
