# frozen_string_literal: true

module Types
  module Analytics
    module CustomDashboards
      class CustomDashboardType < BaseObject
        graphql_name "CustomDashboard"
        authorize :read_custom_dashboard

        description "Customizable analytics dashboard"

        field :id,
          GlobalIDType[::Analytics::CustomDashboard],
          null: false,
          description: "Global ID of the custom dashboard."

        field :name,
          GraphQL::Types::String,
          null: false,
          description: "Display name of the dashboard."

        field :description,
          GraphQL::Types::String,
          null: true,
          description: "Optional summary or purpose of the dashboard."

        # rubocop:disable GraphQL/JSONType -- Dashboard configuration in evolving JSON format. Structure not yet finalized.
        field :config,
          GraphQL::Types::JSON,
          null: false,
          description: "Dashboard layout and widget configuration."

        # rubocop:enable GraphQL/JSONType
        field :organization,
          ::Types::Organizations::OrganizationType,
          null: false,
          description: "Organization that owns the dashboard."

        field :namespace,
          ::Types::NamespaceType,
          null: true,
          description: "Namespace scope of the dashboard, if any."

        field :project,
          ::Types::ProjectType,
          null: true,
          description: "Project scope of the dashboard, if any."

        field :lock_version,
          GraphQL::Types::Int,
          null: false,
          description: "Version used for optimistic concurrency control."

        field :created_at,
          Types::TimeType,
          null: false,
          description: "Timestamp when the dashboard was created."

        field :updated_at,
          Types::TimeType,
          null: false,
          description: "Timestamp when the dashboard was last updated."
      end
    end
  end
end
