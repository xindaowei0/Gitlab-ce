# frozen_string_literal: true

module Gitlab
  module Database
    module LoadBalancing
      module Callbacks
        mattr_accessor :logger_proc
        mattr_accessor :metrics_host_gauge_proc, :track_exception_proc
        mattr_accessor :set_wal_for_proc, :get_wal_for_proc, :del_wal_for_proc
        mattr_accessor :check_feature_flag

        NULL_LOGGER = Logger.new(File::NULL)

        def self.configure!
          yield(self)
        end

        def self.set_wal_for(key, wal, ex:)
          set_wal_for_proc&.call(key, wal, ex: ex)
        end

        def self.get_wal_for(key)
          get_wal_for_proc&.call(key)
        end

        def self.del_wal_for(key)
          del_wal_for_proc&.call(key)
        end

        def self.logger
          logger_proc&.call || NULL_LOGGER
        end

        def self.metrics_host_gauge(labels, value)
          metrics_host_gauge_proc&.call(labels, value)
        end

        def self.track_exception(ex)
          track_exception_proc&.call(ex)
        end

        def self.feature_enabled?(key, thing = nil, type: nil)
          raise "Unsupported feature flag #{key}" unless key.to_s.start_with?("load_balancer_")

          check_feature_flag&.call(key, thing, type: type)
        end
      end
    end
  end
end
