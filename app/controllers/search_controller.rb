# frozen_string_literal: true

class SearchController < ApplicationController
  include ControllerWithCrossProjectAccessCheck
  include SearchHelper
  include RendersCommits

  around_action :allow_gitaly_ref_name_caching

  skip_before_action :authenticate_user!
  requires_cross_project_access if: -> do
    search_term_present = params[:search].present? || params[:term].present?
    search_term_present && !params[:project_id].present?
  end

  layout 'search'

  def show
    @project = search_service.project
    @group = search_service.group

    # Keeping this guard clause to avoid showing an error
    # message when the user access the search page without
    # a search term
    return if params[:search].nil?

    result = search_service.execute

    if result[:status] == :error
      @error = result[:message]

      return
    end

    @search_term = params[:search]
    @scope = search_service.scope
    @show_snippets = search_service.show_snippets?

    @search_results = search_service.search_results
    @search_objects = search_service.search_objects

    render_commits
    eager_load_user_status
    increment_navbar_searches_counter
    check_single_commit_result
  end

  def count
    params.require([:search, :scope])

    scope = search_service.scope
    count = search_service.search_results&.formatted_count(scope) || 0

    render json: { count: count }
  end

  def autocomplete
    term = params[:term]

    @project = search_service.project
    @ref = params[:project_ref] if params[:project_ref].present?

    render json: search_autocomplete_opts(term).to_json
  end

  private

  def render_commits
    return unless @scope == 'commits'

    @search_objects = prepare_commits_for_rendering(@search_objects)
  end

  def eager_load_user_status
    return unless @scope == 'users'
    return if Feature.disabled?(:users_search, default_enabled: true)

    @search_objects = @search_objects.eager_load(:status) # rubocop:disable CodeReuse/ActiveRecord
  end

  def check_single_commit_result
    if @search_results.single_commit_result?
      only_commit = @search_results.objects('commits').first
      query = params[:search].strip.downcase
      found_by_commit_sha = Commit.valid_hash?(query) && only_commit.sha.start_with?(query)

      redirect_to project_commit_path(@project, only_commit) if found_by_commit_sha
    end
  end

  def increment_navbar_searches_counter
    return if params[:nav_source] != 'navbar'

    Gitlab::UsageDataCounters::SearchCounter.increment_navbar_searches_count
  end
end
