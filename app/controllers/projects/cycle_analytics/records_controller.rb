# frozen_string_literal: true

module Projects
  module CycleAnalytics
    class RecordsController < Projects::ApplicationController
      include CycleAnalyticsParams

      before_action :authorize_read_cycle_analytics!
      before_action :authorize_read_issue!, if: -> { stage.subject_model.eql?(Issue) }
      before_action :authorize_read_merge_request!, if: -> { stage.subject_model.eql?(MergeRequest) }

      def index
        render json: data_collector.records_fetcher.serialized_records
      end

      private

      def cycle_analytics_params
        return {} unless params[:cycle_analytics].present?

        params[:cycle_analytics].permit(:start_date)
      end

      def stage
        @stage ||= Analytics::CycleAnalytics::StageFindService.new(parent: project, id: params[:stage_id]).execute
      end

      def data_collector
        @data_collector ||= Gitlab::Analytics::CycleAnalytics::DataCollector.new(stage, {
          from: cycle_analytics_params[:start_date],
          current_user: current_user
        })
      end
    end
  end
end
