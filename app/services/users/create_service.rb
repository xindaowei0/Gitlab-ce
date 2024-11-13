# frozen_string_literal: true

module Users
  class CreateService < BaseService
    include NewUserNotifier

    SeatLimitExceededError = Class.new(StandardError)

    def initialize(current_user, params = {})
      @current_user = current_user
      @params = params.dup
    end

    def execute
      check_seats_available!

      user = build_class.new(current_user, params).execute
      reset_token = user.generate_reset_token if user.recently_sent_password_reset?

      after_create_hook(user, reset_token) if user.save

      user
    rescue SeatLimitExceededError => e
      Gitlab::ErrorTracking.log_exception(e, class: self.class.to_s, user_id: current_user&.id)

      error(e.message, pass_back: { reason: e.class.name.demodulize.underscore.to_sym })
    end

    private

    def after_create_hook(user, reset_token)
      notify_new_user(user, reset_token)
    end

    def build_class
      # overridden by inheriting classes
      Users::BuildService
    end

    def check_seats_available!
      return true unless perform_seat_check?
      return true unless License.current

      licensed_seats = License.current.restricted_user_count

      return true unless licensed_seats

      raise Users::CreateService::SeatLimitExceededError, "AAA" if
        User.billable.limit(licensed_seats).count >= licensed_seats
    end

    def perform_seat_check?
      return false if ::Gitlab::CurrentSettings.check_namespace_plan?

      ::Feature.enabled?(:sm_seat_control_block_overages, :instance, type: :wip)
    end
  end
end

Users::CreateService.prepend_mod_with('Users::CreateService')
