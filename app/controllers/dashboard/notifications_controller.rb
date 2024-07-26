# frozen_string_literal: true

module Dashboard
  class NotificationsController < Dashboard::ApplicationController
    def index
      @notifications = current_user.notifications.order(created_at: :desc)
    end

    def destroy_all
      current_user.notifications.destroy_all
      redirect_to dashboard_notifications_url
    end
  end
end
