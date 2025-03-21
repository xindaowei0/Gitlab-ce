# frozen_string_literal: true

module WorkItems
  module Glql
    class WorkItemsFinder
      ALLOWED_ES_FILTERS = [:label_name, :group_id].freeze
      CONTROL_KEYS = [:sort, :include_ancestors, :include_descendants, :exclude_projects].freeze

      attr_reader :current_user, :params
      attr_accessor :parent

      def initialize(current_user, params = {})
        @current_user = current_user
        @params = params
      end

      def execute
        result = search_service.execute.objects("issues")

        WorkItem.from_es_results(result)
      end

      # The logic for parent_param is copied from app/finders/issuable_finder.rb
      # Otherwise find_all in lib/gitlab/graphql/loaders/issuable_loader.rb fails
      def parent_param=(obj)
        @parent = obj
        params[parent_param] = parent if parent
      end

      def parent_param
        case parent
        when Project
          :project_id
        when Group
          :group_id
        else
          raise "Unexpected parent: #{parent.class}"
        end
      end

      # rubocop: disable CodeReuse/ServiceClass -- need to fix this, for now want to push the code
      def search_service
        Search::GroupService.new(
          current_user,
          params[:group_id],
          {
            search: "*",
            per_page: 100,
            label_name: params[:label_name],
            sort: "created_desc"
          }
        )
      end
      # rubocop: enable CodeReuse/ServiceClass

      def use_elasticsearch_finder?
        elasticsearch_enabled_for_glql? &&
          use_elasticsearch? &&
          use_elasticsearch_for_group? &&
          elasticsearch_fields_supported?
        # TODO: check for URL param to switch between ES and PostgreSQL
      end

      def use_elasticsearch?
        Gitlab::CurrentSettings.elasticsearch_search?
      end

      def use_elasticsearch_for_group?
        params[:group_id].use_elasticsearch?
      end

      def elasticsearch_enabled_for_glql?
        true
      end

      def elasticsearch_fields_supported?
        filter_keys = params.keys - CONTROL_KEYS

        filter_keys.all? { |key| ALLOWED_ES_FILTERS.include?(key) }
      end
    end
  end
end
