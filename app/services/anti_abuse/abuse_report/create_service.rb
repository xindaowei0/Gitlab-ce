# frozen_string_literal: true

module AntiAbuse
  module AbuseReport
    class CreateService < ::BaseService
      attr_reader :abuse_report

      def initialize(params)
        @params = params.dup
      end

      def execute(track_snowplow_event: false)
        return ServiceResponse.error(message: 'AbuseReport record was not created') unless create_abuse_report

        abuse_report.notify

        track_event if track_snowplow_event

        ServiceResponse.success(payload: abuse_report)
      end

      private

      def create_abuse_report
        @abuse_report = ::AbuseReport.new(params)
        @abuse_report.save
      end

      def track_event
        Gitlab::Tracking.event(
          'ReportAbuse',
          'submit_form',
          property: abuse_report.category,
          user: abuse_report.user
        )
      end
    end
  end
end
