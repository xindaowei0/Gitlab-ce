# frozen_string_literal: true

module Gitlab
  module Database
    class UpgradePath
      SCHEDULED_STOPS = [2, 5, 8, 11].freeze
      UPGRADE_PATH = YAML.safe_load_file(Rails.root.join('config/upgrade_path.yml')).freeze

      def self.scheduled_stops
        SCHEDULED_STOPS.map do |minor|
          Gitlab::VersionInfo.new(Gitlab.version_info.major, minor)
        end + [Gitlab::VersionInfo.new(Gitlab.version_info.major + 1, SCHEDULED_STOPS.first)]
      end

      def self.recorded_stops
        UPGRADE_PATH.map do |stop|
          Gitlab::VersionInfo.new(stop["major"], stop["minor"])
        end
      end

      def self.all_stops
        recorded_stops + scheduled_stops
      end

      def self.last_required_stop
        all_stops.select do |stop|
          stop < Gitlab.version_info.without_patch
        end.max
      end

      def self.next_required_stop
        all_stops.select do |stop|
          stop >= Gitlab.version_info.without_patch
        end.min
      end

      def self.required_stop?
        next_required_stop == Gitlab.version_info.without_patch
      end
    end
  end
end
