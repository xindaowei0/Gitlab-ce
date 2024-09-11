# frozen_string_literal: true

module API
  module Entities
    class MergeRequestDiff < Grape::Entity
      expose :id, :head_commit_sha, :base_commit_sha, :start_commit_sha,
        :created_at, :merge_request_id, :state, :real_size, :patch_id_sha
      expose :head_commit_committed_date do |diff, _options|
        diff&.head_commit&.committed_date
      end
      expose :head_commit_committer_name do |diff, _options|
        diff&.head_commit&.committer_name
      end
      expose :head_commit_committer_email do |diff, _options|
        diff&.head_commit&.committer_email
      end
    end
  end
end
