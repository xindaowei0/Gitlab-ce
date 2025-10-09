# frozen_string_literal: true

module Members
  class ApproveInviteService < Members::BaseService
    def initialize(...)
      super

      @member = @params[:member]
    end

    def execute
      return error unless user.verified_email?(invite_email) && member.accept_invite!(user)

      publish_approved_invite_event
      success
    end

    private

    attr_reader :member
    alias_method :user, :current_user
    delegate :invite_email, to: :member

    def error
      super(_("The invitation could not be accepted."))
    end

    def publish_approved_invite_event
      Gitlab::EventStore.publish(
        Members::ApprovedInviteEvent.new(data: {
          source_id: member.source_id,
          source_type: member.source_type,
          user_ids: [user.id],
          member_ids: [member.id]
        })
      )
    end
  end
end
