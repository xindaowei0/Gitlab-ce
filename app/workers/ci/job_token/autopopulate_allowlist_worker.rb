# frozen_string_literal: true

module Ci
  module JobToken
    class AutopopulateAllowlistWorker
      include ApplicationWorker

      feature_category :secrets_management

      urgency :low
      data_consistency :sticky
      idempotent!
      deduplicate :until_executed, including_scheduled: true

      def perform(autopopulation_id)
        autopopulation = Ci::JobToken::AllowlistAutopopulation.find_by_id(autopopulation_id)
        autopopulation.update!(status: :processing)

        sleep(30)

        autopopulation.update!(status: :completed, completed_at: Time.current)
      rescue StandardError => error
        autopopulation.update!(status: :failed, error_message: error, completed_at: Time.current)
      end
    end
  end
end
