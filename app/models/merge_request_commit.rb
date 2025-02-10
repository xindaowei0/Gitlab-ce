# frozen_string_literal: true

class MergeRequestCommit < ApplicationRecord
  include ShaAttribute

  belongs_to :merge_request
  belongs_to :project
  has_many :merge_request_diffs

  belongs_to :commit_author, class_name: 'MergeRequest::DiffCommitUser'
  belongs_to :committer, class_name: 'MergeRequest::DiffCommitUser'

  sha_attribute :sha

  def self.add_to_commit_tree(merge_request_diff, commits, users)
    return if commits.empty?
    mr_commits = []
    head_commit = nil
    root_commit = nil

    # Assumes commits are in order, with parent always being available by the time we are referencing it
    commits.each do |commit|
      sha = commit.sha
      mr_commit = find_by(sha: sha)
      if !mr_commit
        mr_commit = create!(
          merge_request_id: merge_request_diff.merge_request_id,
          project_id: merge_request_diff.project_id,
          sha: Gitlab::Database::ShaAttribute.serialize(sha),
          parent_ids: self.where(sha: commit.parents.map(&:sha)).pluck_primary_key,
          commit_author_id: users[[commit.author_name, commit.author_email]].id,
          committer_id: users[[commit.committer_name, commit.committer_email]].id,
          authored_date: Gitlab::Database.sanitize_timestamp(commit.authored_date),
          committed_date: Gitlab::Database.sanitize_timestamp(commit.committed_date)
        )
      end

      if sha == merge_request_diff.head_commit_sha
        head_commit = mr_commit
      end
      if sha == merge_request_diff.base_commit_sha
        root_commit = mr_commit
      end

      mr_commits << mr_commit
    end

    merge_request_diff.update!(
      merge_request_commit_root_id: root_commit,
      merge_request_commit_head_id: head_commit
    )
  end

  def self.oldest_merge_request_id_per_commit_with_tree(project_id, shas)
    raise "Not implemented yet"
  end
end
