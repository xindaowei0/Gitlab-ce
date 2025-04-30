# frozen_string_literal: true

module Types
  module Ci
    class RunnerWebUrlEdge < ::Types::BaseEdge
      field :edit_url, GraphQL::Types::String, null: true,
        description: 'Web URL of the runner edit page. The value depends on where you put the field in the query, ' \
          'it is null if you do not have access to the page. ' \
          'You can use it for projects or groups.',
        extras: [:parent]
      field :web_url, GraphQL::Types::String, null: true,
        description: 'Web URL of the runner. The value depends on where you put the field in the query, ' \
          'it is null if you do not have access to the page. ' \
          'You can use it for projects or groups.',
        extras: [:parent]

      def initialize(node, connection)
        super

        @runner = node.node
      end

      # here parent is a Keyset::Connection
      def edit_url(parent:)
        return unless current_user.can?(:update_runner, @runner)

        case parent.parent
        when ::Group
          Gitlab::Routing.url_helpers.edit_group_runner_url(parent.parent, @runner)
        when ::Project
          Gitlab::Routing.url_helpers.edit_project_runner_url(parent.parent, @runner)
        end
      end

      def web_url(parent:)
        return unless current_user.can?(:read_runner, @runner)

        case parent.parent
        when ::Group
          Gitlab::Routing.url_helpers.group_runner_url(parent.parent, @runner)
        when ::Project
          Gitlab::Routing.url_helpers.project_runner_url(parent.parent, @runner)
        end
      end

      private

      def current_user
        context[:current_user]
      end
    end
  end
end
