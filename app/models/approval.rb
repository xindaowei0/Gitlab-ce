# frozen_string_literal: true

class Approval < ApplicationRecord
  include CreatedAtFilterable
  include Importable
  include ShaAttribute

  belongs_to :user
  belongs_to :merge_request

  sha_attribute :patch_id_sha

  validates :merge_request_id, presence: true, unless: :importing?
  validates :user_id, presence: true, uniqueness: { scope: [:merge_request_id] }

  scope :with_user, -> { joins(:user) }
  scope :with_invalid_patch_id_sha, ->(patch_id_sha) do
    where.not(patch_id_sha: patch_id_sha).or(where(patch_id_sha: nil))
  end

  after_commit on: :create do
    update_reviewer_state(:approved)
  end

  after_commit on: :destroy do
    update_reviewer_state(:unapproved)
  end

  def update_reviewer_state(state)
    # rubocop: disable CodeReuse/ServiceClass -- Need to update the reviewers state when approved/unapproved
    ::MergeRequests::UpdateReviewerStateService
      .new(project: merge_request.project, current_user: user)
      .execute(merge_request, state)
    # rubocop: enable CodeReuse/ServiceClass
  end
end
