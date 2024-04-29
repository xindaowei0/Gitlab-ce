# frozen_string_literal: true

module Users
  class BroadcastMessageDismissalsController < ApplicationController
    feature_category :onboarding
    urgency :low

    def create
      if broadcast_message_dismissal.persisted?
        respond_to do |format|
          format.json { head :ok }
        end
      else
        respond_to do |format|
          format.json { head :bad_request }
        end
      end
    end

    private

    def broadcast_message_dismissal
      current_user.find_or_create_broadcast_message_dismissal(broadcast_message_id)
    end

    def broadcast_message_id
      params[:broadcast_message_id]
    end
  end
end
