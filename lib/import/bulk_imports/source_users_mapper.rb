# frozen_string_literal: true

module Import
  module BulkImports
    class SourceUsersMapper
      include Gitlab::Utils::StrongMemoize

      class InnerCache
        def initialize(source_user_mapper, import_user)
          @source_user_mapper = source_user_mapper
          @import_user = import_user
        end

        def [](user_identifier)
          find_source_user(user_identifier) || @import_user.id
        end

        # TODO: Add cache for this method
        def find_source_user(user_identifier)
          @source_user_mapper.find_source_user(user_identifier)&.assignee&.id
        end
      end

      def initialize(context:)
        @context = context
      end

      def map
        inner_cache
      end

      def include?(user_identifier)
        inner_cache.find_source_user(user_identifier)
      end

      def default_user_id
        import_user.id
      end

      private

      attr_reader :context

      def root_ancestor
        @root_ancestor ||= context.portable.root_ancestor
      end

      def import_user
        @import_user ||= Gitlab::Import::ImportUserCreator.new(portable: root_ancestor).execute
      end

      def source_user_mapper
        @source_user_mapper ||= Gitlab::Import::SourceUserMapper.new(
          namespace: root_ancestor,
          import_type: SOURCE_DIRECT_TRANSFER,
          source_hostname: context.configuration.source_hostname
        )
      end

      def inner_cache
        @inner_cache ||= InnerCache.new(source_user_mapper, import_user)
      end
    end
  end
end
