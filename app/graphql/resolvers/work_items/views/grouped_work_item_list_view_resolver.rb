# frozen_string_literal: true

module Resolvers
  module WorkItems
    module Views
      class GroupedWorkItemListViewResolver < BaseResolver
        type ::Types::WorkItems::Views::GroupedWorkItemListType, null: true

        argument :scope, ::Types::WorkItems::Views::ScopeInputType,
                 required: true,
                 description: 'Scope of the work items'

        argument :filter, ::Types::WorkItems::Views::FilterInputType,
                 required: false,
                 description: 'Filter to apply to the work items'

        def resolve(args)
          board = Board.find(args[:scope][:board_id])

          { list_definitions: ::Gitlab::WorkItems::Views::ListGenerator.from_board(board) }
        end
      end
    end
  end
end
