# frozen_string_literal: true

module Testing
  class TestingChannel < ApplicationCable::Channel
    def subscribed
      # Reject if no room parameter is provided
      return reject if params[:room].blank?

      stream_from "testing_#{params[:room]}"
    end

    def receive(data)
      # Echo back the received data with a timestamp
      transmit({
        message: data["message"],
        timestamp: Time.current,
        user: current_user.username
      })
    end

    def unsubscribed
      # Any cleanup needed when channel is unsubscribed
    end
  end
end
