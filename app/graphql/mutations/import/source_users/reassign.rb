# frozen_string_literal: true

module Mutations
  module Import
    module SourceUsers
      class Reassign < BaseMutation
        graphql_name 'ImportSourceUserReassign'

        argument :import_source_user_id, Types::GlobalIDType[::Import::SourceUser],
          required: true,
          description: 'Global ID of the import source user.'

        argument :assignee_user_id, Types::GlobalIDType[::User],
          required: true,
          loads: Types::UserType,
          description: 'Global ID of the assignee user.'

        field :import_source_user,
          Types::Import::SourceUserType,
          null: true,
          description: "Import source user after mutation."

        authorize :admin_import_source_user

        def resolve(args)
          if Feature.disabled?(:bulk_import_user_mapping, current_user)
            raise_resource_not_available_error! '`bulk_import_user_mapping` feature flag is disabled.'
          end

          import_source_user = authorized_find!(id: args[:import_source_user_id])
          result = ::Import::SourceUsers::ReassignService.new(import_source_user, args[:assignee_user],
            current_user: current_user).execute

          { import_source_user: result.payload, errors: result.errors }
        end
      end
    end
  end
end
