# frozen_string_literal: true

module Analytics
  module CycleAnalytics
    class MedianEntity < Grape::Entity
      include EntityDateHelper

      expose :value

      private

      def value
        object.presence || distance_of_time_in_words(object)
      end
    end
  end
end
