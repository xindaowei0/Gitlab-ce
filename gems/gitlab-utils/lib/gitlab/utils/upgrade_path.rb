# frozen_string_literal: true

module Gitlab
  module Utils
    class UpgradePath
      SCHEDULED_STOPS = [2, 5, 8, 11].freeze
      attr_reader :upgrade_path, :version_info

      def initialize(upgrade_path, version_info)
        @upgrade_path = upgrade_path
        @version_info = version_info
      end

      def scheduled_stops
        SCHEDULED_STOPS.map do |minor|
          Gitlab::VersionInfo.new(version_info.major, minor)
        end + [Gitlab::VersionInfo.new(version_info.major + 1, SCHEDULED_STOPS.first)]
      end

      def recorded_stops
        upgrade_path.map do |stop|
          Gitlab::VersionInfo.new(stop["major"], stop["minor"])
        end
      end

      def all_stops
        recorded_stops + scheduled_stops
      end

      def last_required_stop
        all_stops.select do |stop|
          stop < version_info.without_patch
        end.max
      end

      def next_required_stop
        all_stops.select do |stop|
          stop >= version_info.without_patch
        end.min
      end

      def required_stop?
        next_required_stop == version_info.without_patch
      end
    end
  end
end
