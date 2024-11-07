# frozen_string_literal: true

module Resolvers
  module Ci
    class JobTokenScopesResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource
      include LooksAhead

      authorize :admin_project

      type ::Types::Ci::JobTokenScope::ScopesType, null: true

      alias_method :project, :object

      # TODO: filter by target type

      def resolve_with_lookahead(**args)
        authorize!(project)

        # # TODO: create a finder
        allowlist = ::Ci::JobToken::Allowlist.new(project, direction: :inbound)

        result = apply_lookahead(allowlist.source_links + allowlist.group_links)

        # result_with_lookahead = apply_lookahead(result)
        {
          ci_job_token_scope_links: result,
          group_links_count: 0,
          project_links_count: 0
        }
        # result
      end

      private 

      def preloads
        {
          source_project: :source_project,
          target: :target,
          added_by: :added_by
        }
      end
    end
  end
end
