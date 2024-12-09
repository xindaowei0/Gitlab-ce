# frozen_string_literal: true

module Resolvers
  module WorkItems
    class DescriptionTemplatesResolver < BaseResolver
      include LooksAhead

      type Types::WorkItems::TypeType.connection_type, null: true

      argument :name, GraphQL::Types::String,
        required: false,
        description: "Fetches the specific DescriptionTemplate."

      argument :search, GraphQL::Types::String,
        required: false,
        description: "Search for DescriptionTemplates by name."

      def resolve_with_lookahead(**_args)
        # TODO: https://gitlab.com/gitlab-org/gitlab/-/issues/501097
        TemplateFinder.all_work_item_templates(object)

        []

        # TemplateFinder.all_template_names returns the following hash per template
        # {
        #   name: "AI Project Proposal",
        #   id: "AI Project Proposal",
        #   key: "AI Project Proposal",
        #   project_id: 8
        # }
        #
        # Under the hood this calls IssueTemplate::template_names(project)
        # This fetches `issue_templates_names_hash` from the Repository calls which calls IssueTemplates parent
        # BaseTemplate.repository_template_names(project)
        # Need to understand what GITALY is, I think is used to cache these values
        #
        # Main issue is that it's trivial to fetch the name / key of the template. I have the path via the project
        # So I know the files are all the keys_to_snake_case.md
        # My issue is, any attempt to fetch the content of a template, either a single find or finding them all
        # Results in the same error
        #
        # `Gitlab::RequestContext::RequestDeadlineExceeded: Request takes longer than 57 seconds`
        # gitlab-development-kit/gitlab/lib/gitlab/request_context.rb:47:in `ensure_deadline_not_exceeded!'
        # Looked at this method, it's a check that the request won't exceed 57 seconds. Didn't dig too deep
        # in to Gitlab::Metrics::System to discover how it benchmarks
      end
    end
  end
end
