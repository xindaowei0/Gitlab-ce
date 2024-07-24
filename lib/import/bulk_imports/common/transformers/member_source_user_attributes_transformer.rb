# frozen_string_literal: true

module Import
  module BulkImports
    module Common
      module Transformers
        class MemberSourceUserAttributesTransformer
          def transform(context, data)
            access_level = data&.dig('access_level', 'integer_value')

            return unless data
            return unless valid_access_level?(access_level)

            source_user = find_or_create_source_user(context, data)

            return if source_user.assignee.import_user?

            {
              user_id: source_user.assignee.id,
              source_user: source_user,
              access_level: access_level,
              created_at: data['created_at'],
              updated_at: data['updated_at'],
              expires_at: data['expires_at'],
              created_by_id: context.current_user.id
            }
          end

          private

          def valid_access_level?(access_level)
            Gitlab::Access.options_with_owner.value?(access_level)
          end

          def find_or_create_source_user(context, data)
            gid = data&.dig('user', 'user_gid')

            source_user_id = GlobalID.parse(gid).model_id
            source_name = data.dig('user', 'name')
            source_username = data.dig('user', 'username')

            source_user_mapper(context).find_or_create_source_user(
              source_user_identifier: source_user_id,
              source_name: source_name,
              source_username: source_username
            )
          end

          def source_user_mapper(context)
            Gitlab::Import::SourceUserMapper.new(
              import_type: SOURCE_DIRECT_TRANSFER,
              namespace: context.portable.root_ancestor,
              source_hostname: context.configuration.source_hostname
            )
          end
        end
      end
    end
  end
end
