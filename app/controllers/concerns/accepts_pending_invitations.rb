# frozen_string_literal: true

module AcceptsPendingInvitations
  extend ActiveSupport::Concern

  def accept_pending_invitations(user: resource)
    return unless valid_to_accept_pending_invitations?(user)

    if user.pending_invitations.load.any?
      user.accept_pending_invitations!
      after_pending_invitations_hook
    end
  end

  def valid_to_accept_pending_invitations?(user)
    user.active_for_authentication?
  end

  def after_pending_invitations_hook
    # no-op
  end
end
