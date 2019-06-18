# frozen_string_literal: true

class Branches::DivergingCommitCountsService
  def initialize(repository)
    @repository = repository
    @cache = Gitlab::RepositoryCache.new(repository)
  end

  def call(branch_sha)
    if Feature.enabled?('gitaly_count_diverging_commits_no_max')
      return diverging_commit_counts_without_max(branch_sha)
    end

    diverging_commit_counts(branch_sha)
  end

  private

  attr_reader :repository, :cache

  delegate :raw_repository, to: :repository

  def diverging_commit_counts(branch_sha)
    ## TODO: deprecate the below code after 12.0
    @root_ref_hash ||= raw_repository.commit(repository.root_ref).id
    cache.fetch(:"diverging_commit_counts_#{branch_sha}") do
      number_commits_behind, number_commits_ahead =
        repository.raw_repository.diverging_commit_count(
          @root_ref_hash,
          branch_sha,
          max_count: Repository::MAX_DIVERGING_COUNT)

      if number_commits_behind + number_commits_ahead >= Repository::MAX_DIVERGING_COUNT
        { distance: Repository::MAX_DIVERGING_COUNT }
      else
        { behind: number_commits_behind, ahead: number_commits_ahead }
      end
    end
  end

  def diverging_commit_counts_without_max(branch_sha)
    @root_ref_hash ||= raw_repository.commit(repository.root_ref).id
    cache.fetch(:"diverging_commit_counts_without_max_#{branch_sha}") do
      number_commits_behind, number_commits_ahead =
        raw_repository.diverging_commit_count(
          @root_ref_hash,
          branch_sha)

      { behind: number_commits_behind, ahead: number_commits_ahead }
    end
  end
end
