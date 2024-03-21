# frozen_string_literal: true

module Users
  class MergeRequestInteraction
    include ::Gitlab::Utils::StrongMemoize

    def initialize(user:, merge_request:)
      @user = user
      @merge_request = merge_request
    end

    def declarative_policy_subject
      merge_request
    end

    def can_merge?
      merge_request.can_be_merged_by?(user)
    end

    def can_update?
      user.can?(:update_merge_request, merge_request)
    end

    def review_state
      if review&.state.nil?
        reviewer&.state || "unreviewed"
      else
        review.state
      end
    end

    def reviewed?
      if review&.state.nil?
        reviewer&.reviewed? || false
      else
        review.reviewed?
      end
    end

    def approved?
      merge_request.approvals.any? { |app| app.user_id == user.id }
    end

    private

    def reviewer
      merge_request.merge_request_reviewers.find { |r| r.user_id == user.id }
    end
    strong_memoize_attr :reviewer

    def review
      merge_request.reviews.reverse.find { |r| r.author_id == user.id }
    end
    strong_memoize_attr :reviewer

    attr_reader :user, :merge_request
  end
end

::Users::MergeRequestInteraction.prepend_mod_with('Users::MergeRequestInteraction')
