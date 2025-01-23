# frozen_string_literal: true

module Resolvers
  module WorkItems
    class DescriptionTemplatesResolver < BaseResolver
      type ::Types::WorkItems::DescriptionTemplateType.connection_type, null: true

      argument :template_content_input, ::Types::WorkItems::DescriptionTemplateContentInputType,
        required: false,
        description: "Input for fetching a specific Descriptiontemplate."

      argument :name, GraphQL::Types::String,
        required: false,
        description: "Fetches the specific DescriptionTemplate.",
        deprecated: { milestone: '17.9',
                      reason: 'name and project ID are both required for fetching,
                       use DescriptionTemplateContentInputType instead' }

      argument :search, GraphQL::Types::String,
        required: false,
        description: "Search for DescriptionTemplates by name.",
        deprecated: { milestone: '17.8', reason: 'search on template names is performed on the FE only' }

      alias_method :namespace, :object

      def resolve(**args)
        project = fetch_templates_project(namespace)
        return [] unless project

        all_templates = Array.wrap(::TemplateFinder.new(:issues, project).execute)

        if args[:template_content_input]
          return all_templates.select do |template|
            template.project_id == args[:template_content_input].project_id &&
                template.name == args[:template_content_input].name
          end
        end

        all_templates

      rescue Gitlab::Template::Finders::RepoTemplateFinder::FileNotFoundError, ActiveRecord::RecordNotFound
        []
      end

      private

      def fetch_templates_project(namespace)
        return namespace.project if namespace.is_a?(::Namespaces::ProjectNamespace)

        project = Project.find(namespace.file_template_project_id)

        return unless current_user&.can?(:read_project, project)

        project
      end
    end
  end
end
