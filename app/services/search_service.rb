# frozen_string_literal: true

class SearchService
  include Gitlab::Allowable
  include Gitlab::Utils::StrongMemoize

  # Using a min search term by default of 3 because of the trigram
  # indexes we already have in place.
  SEARCH_TERM_MIN_LENGTH = 3
  SEARCH_TERM_LENGTH_ERROR_MESSAGE = "Search term must be at least %{length} characters long" % { length: SEARCH_TERM_MIN_LENGTH }.freeze

  def initialize(current_user, params = {})
    @current_user = current_user
    @params = params.dup
  end

  # rubocop: disable CodeReuse/ActiveRecord
  def project
    strong_memoize(:project) do
      next if params[:project_id].blank?

      the_project = Project.find_by(id: params[:project_id])
      the_project if can?(current_user, :read_project, the_project)
    end
  end
  # rubocop: enable CodeReuse/ActiveRecord

  # rubocop: disable CodeReuse/ActiveRecord
  def group
    strong_memoize(:group) do
      next if params[:group_id].blank?

      the_group = Group.find_by(id: params[:group_id])
      the_group if can?(current_user, :read_group, the_group)
    end
  end
  # rubocop: enable CodeReuse/ActiveRecord

  def show_snippets?
    strong_memoize(:show_snippets) do
      params[:snippets] == 'true'
    end
  end

  delegate :scope, to: :search_service

  def execute
    return error(SEARCH_TERM_LENGTH_ERROR_MESSAGE) unless search_param_valid?

    success(search_results: search_service.execute)
  end

  # The memoization is necessary at the moment because this service
  # receives calls to `search_results` and `search_objects` in the
  # same request.
  def search_results
    strong_memoize(:search_results) do
      execute[:search_results] || Search::BlankResultsService.new
    end
  end

  def search_objects
    strong_memoize(:search_objects) do
      search_results.objects(scope, params[:page])
    end
  end

  def search_param_valid?
    params[:search].to_s.length >= SEARCH_TERM_MIN_LENGTH
  end

  private

  def search_service
    @search_service ||=
      if project
        Search::ProjectService.new(project, current_user, params)
      elsif show_snippets?
        Search::SnippetService.new(current_user, params)
      elsif group
        Search::GroupService.new(current_user, group, params)
      else
        Search::GlobalService.new(current_user, params)
      end
  end

  def error(message)
    {
      message: message,
      status: :error
    }
  end

  def success(pass_back = {})
    pass_back.merge(status: :success)
  end

  attr_reader :current_user, :params
end
