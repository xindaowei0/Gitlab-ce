# frozen_string_literal: true

module Analytics
  module CycleAnalytics
    class CycleAnalyticsEntity < Grape::Entity
      include RequestAwareEntity

      expose :events, using: CycleAnalytics::EventEntity
      expose :stages, using: CycleAnalytics::StageEntity
      expose :summary
      expose :permissions

      def events
        Gitlab::Analytics::CycleAnalytics::StageEvents.events
      end
    end
  end
end
