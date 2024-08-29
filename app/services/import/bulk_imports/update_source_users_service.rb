# frozen_string_literal: true

module Import
  module BulkImports
    class UpdateSourceUsersService
      # Default API max page size
      BATCH_SIZE = GitlabSchema.default_max_page_size

      def initialize(bulk_import:, namespace:, options: {})
        @bulk_import = bulk_import
        @namespace = namespace
        @minimum_batch_size = options[:minimum_batch_size] || BATCH_SIZE
      end

      def execute
        return if source_users_with_missing_information.count < minimum_batch_size

        fetch_users_data.each do |user_data|
          update_source_user(user_data)
        end
      end

      private

      attr_reader :bulk_import, :namespace, :force, :minimum_batch_size

      def graphql_client
        @graphql_client ||= ::BulkImports::Clients::Graphql.new(
          url: bulk_import.configuration.url,
          token: bulk_import.configuration.access_token
        )
      end

      def source_users_with_missing_information
        Import::SourceUser.source_users_with_missing_information(
          namespace: namespace,
          source_hostname: bulk_import.configuration.source_hostname,
          import_type: Import::SOURCE_DIRECT_TRANSFER
        )
      end

      def find_source_user(source_user_identifier)
        Import::SourceUser.find_source_user(
          source_user_identifier: source_user_identifier,
          namespace: namespace,
          source_hostname: bulk_import.configuration.source_hostname,
          import_type: Import::SOURCE_DIRECT_TRANSFER
        )
      end

      def user_global_ids(batch)
        batch.map do |source_user|
          Gitlab::GlobalId.as_global_id(source_user.source_user_identifier, model_name: 'User').to_s
        end
      end

      def fetch_users_data
        parsed_query = graphql_client.parse(Common::Graphql::GetUsersQuery.new.to_s)

        Enumerator.new do |yielder|
          source_users_with_missing_information.each_batch(of: BATCH_SIZE, order: :desc) do |batch|
            ids = user_global_ids(batch)
            has_next_page = true
            next_page = nil

            next if ids.size < minimum_batch_size

            # Make subsequent API calls if the API is configured with a max
            # page size smaller than the default value
            while has_next_page
              response = graphql_client.execute(parsed_query, ids: ids, after: next_page).original_hash

              next_page = response.dig('page_info', 'next_page')
              has_next_page = response.dig('page_info', 'has_next_page')
              users = response.dig('data', 'users', 'nodes')

              next unless users

              users.each do |user|
                yielder << user
              end
            end
          end
        end
      end

      def update_source_user(user_data)
        source_user_identifier = GlobalID.parse(user_data['id'])&.model_id
        return unless source_user_identifier

        source_name = user_data['name']
        source_username = user_data['username']

        source_user = find_source_user(source_user_identifier)
        return unless source_user

        # Only update attributes that are blank, as other concurrent
        # executions of the pipeline may have already updated the source user
        params = {}
        params[:source_name] = source_name if source_name && source_user.source_name.blank?
        params[:source_username] = source_username if source_username && source_user.source_username.blank?

        return if params.blank?

        result = SourceUsers::UpdateService.new(source_user, params).execute

        return if result.success?

        logger.error(
          log_params(message: 'Failed to update source user', source_user_id: source_user.id,
            error: result.message)
        )
      end
    end
  end
end
