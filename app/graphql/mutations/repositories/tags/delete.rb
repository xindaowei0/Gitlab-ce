# frozen_string_literal: true

module Mutations
  module Repositories
    module Tags
      class Delete < BaseMutation
        graphql_name 'TagDelete'

        include FindsProject

        argument :project_path, GraphQL::Types::ID,
          required: true,
          description: 'Project full path the branch is associated with.'

        argument :name, GraphQL::Types::String,
          required: true,
          description: 'Name of the tag.'

        field :tag,
          Types::Repositories::TagType,
          null: true,
          description: 'Tag after mutation.'

        authorize :admin_tag

        def resolve(project_path:, name:)
          project = authorized_find!(project_path)

          tag = project.repository.find_tag(name)
          return { errors: ['No such tag'] } unless tag

          raise_resource_not_available_error! unless can_delete_tag?(tag)

          result = ::Tags::DestroyService.new(project, current_user)
                     .execute(name, skip_find: true)

          {
            tag: nil,
            errors: result[:status] == :success ? [] : Array.wrap(result[:message])
          }
        end

        private

        def can_delete_tag?(tag)
          Ability.allowed?(current_user, :delete_tag, tag)
        end
      end
    end
  end
end
