# frozen_string_literal: true

module Search
  class GlobalService
    include Search::Filter
    include Gitlab::Utils::StrongMemoize

    LEGACY_ALLOWED_SCOPES = %w[projects issues merge_requests milestones users].freeze

    attr_accessor :current_user, :params

    def initialize(user, params)
      @current_user = user
      @params = params.dup
    end

    def execute
      Gitlab::SearchResults.new(current_user,
        params[:search],
        projects,
        order_by: params[:order_by],
        sort: params[:sort],
        filters: filters
      )
    end

    # rubocop: disable CodeReuse/ActiveRecord
    def projects
      @projects ||= ::ProjectsFinder.new(current_user: current_user).execute.preload(:topics, :project_topics, :route)
    end

    def allowed_scopes
      if Feature.enabled?(:search_scope_registry, :instance)
        Search::Scopes.available_for_context(
          context: :global,
          search_type: allowed_scopes_search_type
        )
      else
        legacy_allowed_scopes
      end
    end

    def search_type
      'basic'
    end

    def scope
      strong_memoize(:scope) do
        next params[:scope] if params[:scope].present? && allowed_scopes.include?(params[:scope])

        # Use centralized default scope logic with automatic fallback
        if Feature.enabled?(:search_scope_registry, :instance)
          Search::Scopes.default_scope(
            context: :global,
            search_type: allowed_scopes_search_type,
            user: current_user
          )
        else
          # Legacy fallback
          'projects'
        end
      end
    end

    private

    def legacy_allowed_scopes
      LEGACY_ALLOWED_SCOPES
    end

    def allowed_scopes_search_type
      :basic
    end
  end
end

Search::GlobalService.prepend_mod_with('Search::GlobalService')
