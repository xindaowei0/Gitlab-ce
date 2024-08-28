# frozen_string_literal: true

module Mutations
  module Todos
    class Snooze < ::Mutations::BaseMutation
      graphql_name 'TodoSnooze'

      authorize :update_todo

      argument :id,
        ::Types::GlobalIDType[::Todo],
        required: true,
        description: 'Global ID of the to-do item to be snoozed.'

      argument :snooze_until,
        ::Types::TimeType,
        required: true,
        description: 'Time until which the todo should be snoozed.'

      field :todo, Types::TodoType,
        null: false,
        description: 'Requested to-do item.'

      def resolve(id:, snooze_until:)
        todo = authorized_find!(id: id)

        {
          todo: todo,

          # This is done to suppress Lint/UnusedMethodArgument errors.
          # Remove this once the mutation is properly implemented.
          snoozed_until: snooze_until
        }
      end
    end
  end
end
