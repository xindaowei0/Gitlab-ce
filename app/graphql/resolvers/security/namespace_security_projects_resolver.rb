# frozen_string_literal: true

module Resolvers
  module Security
    class NamespaceSecurityProjectsResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource

      argument :namespace_id, Types::GlobalIDType[::Namespace],
        required: true,
        description: 'Global ID of the namespace.'

      argument :search, GraphQL::Types::String,
        required: false,
        description: 'Search projects by name.'

      argument :vulnerability_count_filters, [Types::Security::VulnerabilityCountFilterInputType],
        required: false,
        description: 'Filter projects by vulnerability counts using comparison operators.'

      argument :security_analyzer_filters, [Types::Security::AnalyzerFilterInputType],
        required: false,
        description: 'Filter projects by analyzer type and status.'

      type Types::ProjectType.connection_type, null: true
      authorize :read_security_inventory

      alias_method :group, :object

      def resolve(**args)
        # This resolver filters projects-related records from the sec_db, than loads the projects based on the
        # project_ids returned from that paginated list of ids.
        namespace = authorized_find!(id: args[:namespace_id])
        security_result = fetch_paginated_security_data(args, namespace)
        return empty_connection if security_result[:ids].empty?

        projects = fetch_projects_by_ids(security_result[:ids], namespace)
        create_cross_db_connection(projects, security_result)
      end

      private

      def fetch_paginated_security_data(params, namespace)
        ::Security::InventoryFilters::ProjectsFinderService.new(
          namespace: namespace,
          params: params
        ).execute
      end

      def fetch_projects_by_ids(ids, namespace)
        finder_params = { include_subgroups: false, include_archived: false, ids: ids }

        ::Namespaces::ProjectsFinder.new(
          namespace: namespace,
          current_user: current_user,
          params: finder_params
        ).execute
      end

      def create_cross_db_connection(projects, security_result)
        items = projects.to_a
        page_info = security_result[:page_info]

        items.define_singleton_method(:start_cursor) { page_info[:start_cursor] }
        items.define_singleton_method(:end_cursor) { page_info[:end_cursor] }

        connection = ::Gitlab::Graphql::Pagination::ExternallyPaginatedArrayConnection.new(
          items,
          context: context,
          max_page_size: context.schema.default_max_page_size
        )

        connection.define_singleton_method(:next_page?) { page_info[:has_next_page] }
        connection.define_singleton_method(:has_next_page) { page_info[:has_next_page] }
        connection.define_singleton_method(:previous_page?) { page_info[:has_previous_page] }
        connection.define_singleton_method(:has_previous_page) { page_info[:has_previous_page] }

        connection
      end

      def empty_connection
        GraphQL::Pagination::ArrayConnection.new(
          [], context: context, max_page_size: context.schema.default_max_page_size
        )
      end
    end
  end
end
