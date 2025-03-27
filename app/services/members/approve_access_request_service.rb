# frozen_string_literal: true

module Members
  class ApproveAccessRequestService < Members::BaseService
    include ::GitlabSubscriptions::MemberManagement::PromotionManagementUtils

    NonBillableUserPromotionError = Class.new(StandardError)

    def execute(access_requester, skip_authorization: false, skip_log_audit_event: false)
      validate_access!(access_requester) unless skip_authorization

      access_requester.access_level = params[:access_level] if params[:access_level]
      seat_check!(access_requester)

      access_requester.accept_request(current_user)

      after_execute(member: access_requester, skip_log_audit_event: skip_log_audit_event)

      success(access_requester)
    rescue NonBillableUserPromotionError => e
      Gitlab::ErrorTracking.log_exception(e, class: self.class.to_s, user_id: current_user&.id)

      error(e.message, pass_back: { reason: e.class.name.demodulize.underscore.to_sym })
    end

    private

    def after_execute(member:, skip_log_audit_event:)
      super

      resolve_access_request_todos(member)
    end

    def validate_access!(access_requester)
      raise Gitlab::Access::AccessDeniedError unless can_approve_access_requester?(access_requester)

      if approving_member_with_owner_access_level?(access_requester) &&
          cannot_assign_owner_responsibilities_to_member_in_project?(access_requester)
        raise Gitlab::Access::AccessDeniedError
      end
    end

    def seat_check!(access_requester)
      return unless member_promotion_management_enabled? &&
        ::User.non_billable_users_for_billable_management([access_requester.user.id]).present? &&
        promotion_management_required_for_role?(new_access_level: access_requester.access_level)

      message = s_(
        'ApproveAccessRequest | Cannot approve user on this billable role. ' \
          'Please invite the user on a non-billable role.'
      )

      Members::DestroyService.new(current_user).execute(
        access_requester
      )

      raise ::Members::ApproveAccessRequestService::NonBillableUserPromotionError, message
    end

    def can_approve_access_requester?(access_requester)
      can?(current_user, :admin_member_access_request, access_requester.source)
    end

    def approving_member_with_owner_access_level?(access_requester)
      access_level_value = params[:access_level] || access_requester.access_level

      access_level_value == Gitlab::Access::OWNER
    end
  end
end

Members::ApproveAccessRequestService.prepend_mod_with('Members::ApproveAccessRequestService')
