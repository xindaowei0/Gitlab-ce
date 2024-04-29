# frozen_string_literal: true

module Mutations
  module Ml
    module ModelVersions
      class Destroy < BaseMutation
        graphql_name 'MlModelVersionDestroy'

        authorize :write_model_registry

        include FindsProject

        argument :project_path, GraphQL::Types::ID,
          required: true,
          description: "Project the model version to mutate is in."

        argument :id, ::Types::GlobalIDType[::Ml::ModelVersion],
          required: true,
          description: 'Global ID of the model version to be deleted.'

        field :message, GraphQL::Types::String,
          null: true,
          description: 'Model version deletion result message.'

        def resolve(**args)
          project = authorized_find!(args[:project_path])

          model = ::Ml::ModelVersion.by_project_id_and_id(project.id, args[:id].model_id)

          return { errors: ['Model version not found'] } unless model

          result = ::Ml::DestroyModelVersionService.new(model, current_user).execute

          {
            message: result.success? ? result[:message] : nil,
            errors: result.error? ? Array.wrap(result[:message]) : []
          }
        end
      end
    end
  end
end
