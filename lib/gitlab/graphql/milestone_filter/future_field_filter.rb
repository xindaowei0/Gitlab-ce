# frozen_string_literal: true

module Gitlab
  module Graphql
    module MilestoneFilter
      class FutureFieldFilter < GraphQL::Language::Visitor
        def self.filter(query)
          new(GraphQL.parse(query))
          .visit
          .to_query_string
        end

        def on_field(node, parent)
          return super(DELETE_NODE, parent) if future_field?(node)

          super
        end

        def future_field?(node)
          milestone = node
          .directives
          .find { |d| d.name == "introduced" }
          &.arguments
          &.find { |a| a.name == "milestone" }
          &.value
          &.then { |value| ::Gitlab::VersionInfo.parse_from_milestone(value) if value }

          milestone.present? &&
            milestone > Gitlab.version_info
        end
      end
    end
  end
end
