# frozen_string_literal: true

module Users
  module SupportPin
    class BaseService
      def initialize(user)
        @user = user
      end

      def pin_key
        "support_pin:#{@user.id}"
      end

      def pin_expiration_time
        24.hours.from_now
      end
    end
  end
end
