# frozen_string_literal: true

class MergeRequestCommit < ApplicationRecord
  include ShaAttribute

  belongs_to :commit_author, class_name: 'MergeRequest::DiffCommitUser'
  belongs_to :committer, class_name: 'MergeRequest::DiffCommitUser'

  sha_attribute :sha

  attribute :trailers, ::Gitlab::Database::Type::IndifferentJsonb.new
  validates :trailers, json_schema: { filename: 'git_trailers' }

  # Creates a new row, or returns an existing one if a row already exists.
  def self.find_or_create(metadata = {})
    find_or_create_by!(metadata)
  rescue ActiveRecord::RecordNotUnique
    retry
  end
end
