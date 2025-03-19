# frozen_string_literal: true

module Users
  class BannedUserBaseService < BaseService
    def initialize(current_user)
      @current_user = current_user
    end

    def execute(user)
      return permission_error unless allowed?
      return state_error(user) unless valid_state?(user)

      if update_user(user)
        after_execute(user)
        success
      else
        messages = user.errors.full_messages
        error(messages.uniq.join('. '))
      end
    end

    private

    attr_reader :current_user

    # Overridden in Users::BanService
    def track_event(_); end

    def state_error(user)
      error(_("You cannot %{action} %{state} users." % { action: action.to_s, state: user.state }), :forbidden)
    end

    def allowed?
      can?(current_user, :admin_all_resources)
    end

    def permission_error
      error(_("You are not allowed to %{action} a user" % { action: action.to_s }), :forbidden)
    end

    def log_event(user)
      Gitlab::AppLogger.info(
        message: "User #{action}",
        username: user.username.to_s,
        user_id: user.id,
        email: user.email.to_s,
        "#{action}_by": current_user.username.to_s,
        ip_address: current_user.current_sign_in_ip.to_s
      )
    end

    def after_execute(user)
      log_event(user)
      track_event(user)
    end
  end
end
