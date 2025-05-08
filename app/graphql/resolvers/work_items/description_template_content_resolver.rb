# frozen_string_literal: true

module Resolvers
  module WorkItems
    class DescriptionTemplateContentResolver < BaseResolver
      type ::Types::WorkItems::DescriptionTemplateType, null: true

      argument :template_content_input, ::Types::WorkItems::DescriptionTemplateContentInputType,
        required: true,
        description: "Input for fetching a specific description template."

      def resolve(args)
        project = Project.find(args[:template_content_input].project_id)
        return unless project && user_project_member?(project)

        ::TemplateFinder.new(:issues, project,
          { name: args[:template_content_input].name, source_template_project_id: project.id }).execute

      rescue Gitlab::Template::Finders::RepoTemplateFinder::FileNotFoundError, ActiveRecord::RecordNotFound
        nil
      end

      private

      def user_project_member?(project)
        return true unless project.repository_access_level <= 10

        project.member(current_user) || project.group.member(current_user)
      end
    end
  end
end
