# frozen_string_literal: true

module Mutations
  module Pages
    class SetPagesForceHttps < Base
      graphql_name 'SetPagesForceHttps'

      argument :id,
        ::Types::GlobalIDType[::Project],
        required: true,
        description: "Indicates the id of the project."

      argument :value,
        GraphQL::Types::Boolean,
        required: true,
        description: "Indicates if user want to enforce https for their pages."

      field :project,
        ::Types::ProjectType,
        null: false,
        description: "All information of the project."

      authorize :admin_project

      def resolve(id:, value:)
        project = authorized_find!(id: id)

        project.set_pages_force_https(value)

        {
          project: project,
          errors: errors_on_object(project)
        }
      end
    end
  end
end
