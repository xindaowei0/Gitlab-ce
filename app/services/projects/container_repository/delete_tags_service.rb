# frozen_string_literal: true

module Projects
  module ContainerRepository
    class DeleteTagsService < BaseService
      LOG_DATA_BASE = { service_class: self.to_s }.freeze

      def initialize(project, user = nil, params = {})
        super

        @force = params[:force] || false
      end

      def execute(container_repository)
        @container_repository = container_repository

        unless container_expiration_policy?
          return error('access denied') unless can?(current_user, :destroy_container_image, project)
        end

        @tag_names = params[:tags]
        return error('no tags specified') if @tag_names.blank?

        unless @force
          @tag_names = filter_out_protected!(@tag_names)
          return error('cannot delete protected tag') if @tag_names.blank?
        end

        delete_tags
      end

      private

      def delete_tags
        delete_service
          .execute
          .tap { |response| log_response(response) }
      end

      def delete_service
        if @container_repository.client.supports_tag_delete?
          ::Projects::ContainerRepository::Gitlab::DeleteTagsService.new(@container_repository, @tag_names)
        else
          ::Projects::ContainerRepository::ThirdParty::DeleteTagsService.new(@container_repository, @tag_names)
        end
      end

      def filter_out_protected!(tag_names)
        tag_rules = ::ContainerRegistry::Protection::TagRule.tag_name_patterns_for_project(project.id)
        return tag_names if tag_rules.empty?

        patterns = tag_rules.map { |rule| ::Gitlab::UntrustedRegexp.new(rule.tag_name_pattern) }

        tag_names.reject! do |tag_name|
          patterns.detect do |pattern|
            pattern.match?(tag_name)
          end
        end
      end

      def log_response(response)
        log_data = LOG_DATA_BASE.merge(
          container_repository_id: @container_repository.id,
          project_id: @container_repository.project_id,
          message: 'deleted tags',
          deleted_tags_count: response[:deleted]&.size
        ).compact

        if response[:status] == :success
          log_info(log_data)
        else
          log_data[:message] = response[:message]
          log_error(log_data)
        end
      end

      def container_expiration_policy?
        params[:container_expiration_policy].present?
      end
    end
  end
end

Projects::ContainerRepository::DeleteTagsService.prepend_mod_with('Projects::ContainerRepository::DeleteTagsService')
