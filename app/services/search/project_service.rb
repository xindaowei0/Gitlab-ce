# frozen_string_literal: true

module Search
  class ProjectService
    include Search::Filter
    include Gitlab::Utils::StrongMemoize

    LEGACY_ALLOWED_SCOPES = %w[blobs issues merge_requests wiki_blobs commits notes milestones users].freeze

    attr_accessor :project, :current_user, :params

    def initialize(user, project, params)
      @current_user = user
      @project = project
      @params = params.dup
    end

    def execute
      Gitlab::ProjectSearchResults.new(current_user,
        params[:search],
        project: project,
        repository_ref: params[:repository_ref],
        order_by: params[:order_by],
        sort: params[:sort],
        filters: filters
      )
    end

    def allowed_scopes
      if Feature.enabled?(:search_scope_registry, :instance)
        Search::Scopes.available_for_context(
          context: :project,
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
        search_navigation = Search::Navigation.new(user: current_user, project: project)
        scope = params[:scope]
        next scope if allowed_scopes.include?(scope) && search_navigation.tab_enabled_for_project?(scope.to_sym)

        # Use centralized default scope logic with automatic fallback
        if Feature.enabled?(:search_scope_registry, :instance)
          default = Search::Scopes.default_scope(
            context: :project,
            search_type: allowed_scopes_search_type,
            user: current_user
          )

          # Check if default is enabled for this project, otherwise find first enabled scope
          if default && search_navigation.tab_enabled_for_project?(default.to_sym)
            default
          else
            allowed_scopes.find do |s|
              search_navigation.tab_enabled_for_project?(s.to_sym)
            end
          end
        else
          # Legacy fallback
          allowed_scopes.find do |s|
            search_navigation.tab_enabled_for_project?(s.to_sym)
          end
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

Search::ProjectService.prepend_mod_with('Search::ProjectService')
