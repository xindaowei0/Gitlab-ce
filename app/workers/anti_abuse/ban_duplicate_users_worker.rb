# frozen_string_literal: true

module AntiAbuse
  class BanDuplicateUsersWorker
    include ApplicationWorker

    data_consistency :delayed

    idempotent!
    feature_category :instance_resiliency
    urgency :low

    def perform(banned_user_id)
      @banned_user = User.find_by_id(banned_user_id)
      return unless banned_user&.banned?

      ban_users_by_detumbled_email!
    end

    private

    attr_reader :banned_user

    def ban_users_by_detumbled_email!
      return unless Feature.enabled?(:auto_ban_via_detumbled_email, banned_user, type: :gitlab_com_derisk)

      reason = "User #{banned_user.id} was banned with the same detumbled email address"

      User.active.by_detumbled_emails(banned_user.verified_detumbled_emails).each do |user|
        ban_user!(user, reason)
      end
    end

    def ban_user!(user, reason)
      return if user.enterprise_user?
      return if user.belongs_to_paid_namespace?(exclude_trials: true)

      user.ban!
      record_custom_attribute(user, reason)
      log_event(user, reason)
    end

    def record_custom_attribute(user, reason)
      custom_attribute = {
        user_id: user.id,
        key: UserCustomAttribute::AUTO_BANNED_BY,
        value: reason
      }
      UserCustomAttribute.upsert_custom_attributes([custom_attribute])
    end

    def log_event(user, reason)
      Gitlab::AppLogger.info(
        message: "Duplicate user auto-ban",
        reason: reason,
        username: user.username.to_s,
        user_id: user.id,
        email: user.email.to_s,
        triggered_by_banned_user_id: banned_user.id,
        triggered_by_banned_username: banned_user.username
      )
    end
  end
end
