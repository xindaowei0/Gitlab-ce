# frozen_string_literal: true

module Mutations
  module Analytics
    module CustomDashboards
      class Create < BaseMutation
        graphql_name 'CreateCustomDashboard'
        description "Creates a custom dashboard in an organization."

        include Gitlab::Graphql::Authorize::AuthorizeResource

        authorize :read_organization

        argument :organization_id,
          ::Types::GlobalIDType[::Organizations::Organization],
          required: true,
          description: "Organization the dashboard belongs to."

        argument :name, GraphQL::Types::String,
          required: true,
          description: "Dashboard name."

        argument :description, GraphQL::Types::String,
          required: false,
          description: "Dashboard description."

        # rubocop:disable GraphQL/JSONType -- Dashboard configuration in evolving JSON format. Structure not yet finalized.
        argument :config, GraphQL::Types::JSON,
          required: true,
          description: "Dashboard layout/config JSON."
        # rubocop:enable GraphQL/JSONType

        argument :namespace_id, ::Types::GlobalIDType[::Namespace],
          required: false,
          description: "Namespace to scope the dashboard to."

        argument :project_id, ::Types::GlobalIDType[::Project],
          required: false,
          description: "Project to scope the dashboard to."

        field :dashboard, ::Types::Analytics::CustomDashboards::CustomDashboardType,
          null: true,
          description: "Newly created dashboard."

        field :errors, [GraphQL::Types::String],
          null: false,
          description: "Errors encountered during creation."

        def resolve(organization_id:, namespace_id: nil, project_id: nil, **attributes)
          organization = authorized_find!(id: organization_id)

          if namespace_id.present? && project_id.present?
            raise Gitlab::Graphql::Errors::ArgumentError, "Provide either namespaceId **or** projectId, not both"
          end

          scope_params = {}

          scope_params[:namespace_id] = GlobalID::Locator.locate(namespace_id)&.id if namespace_id
          scope_params[:project_id] = GlobalID::Locator.locate(project_id)&.id if project_id

          params = attributes.merge(
            organization_id: organization.id,
            **scope_params,
            created_by_id: current_user.id,
            updated_by_id: current_user.id
          )

          response = ::Analytics::CustomDashboards::CreateService
            .new(current_user: current_user, params: params)
            .execute

          if response.success?
            { dashboard: response.payload[:dashboard], errors: [] }
          else
            { dashboard: nil, errors: Array(response.message) }
          end
        end
      end
    end
  end
end
