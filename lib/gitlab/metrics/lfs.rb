# frozen_string_literal: true

module Gitlab
  module Metrics
    module Lfs
      COUNTER_PREFIX = 'gitlab_lfs'

      module ClassMethods
        INITIALIZATION_MUTEX = Mutex.new

        def [](name)
          known_metrics[name] || initialize_metric(name)
        end

        def initialize_metric(name)
          INITIALIZATION_MUTEX.synchronize do
            next known_metrics[name] if initialized?(name)

            known_metrics[name] = new(name)
          end
        end

        def initialized?(name)
          known_metrics.key?(name)
        end

        private

        def known_metrics
          @known_metrics ||= {}
        end
      end

      def self.included(mod)
        mod.extend(ClassMethods)
      end

      attr_reader :name

      def initialize(name)
        @name = name
        @initialized = false
      end

      def increment
        numerator_counter.increment
      end

      class << self
        def record_update_objects
          Gitlab::Metrics::Lfs::ErrorRate[:update_objects_total].increment
        end

        def record_update_objects_error
          Gitlab::Metrics::Lfs::ErrorRate[:update_objects_error_total].increment
        end

        def record_check_objects
          Gitlab::Metrics::Lfs::ErrorRate[:check_objects_total].increment
        end

        def record_check_objects_error
          Gitlab::Metrics::Lfs::ErrorRate[:checks_objects_error_total].increment
        end

        def record_link_lfs_objects
          Gitlab::Metrics::Lfs::ErrorRate[:link_objects_total].increment
        end

        def record_link_lfs_objects_error
          Gitlab::Metrics::Lfs::ErrorRate[:link_objects_error_total].increment
        end

        def record_validate_oids_total
          Gitlab::Metrics::Lfs::ErrorRate[:validate_oids_total].increment
        end

        def record_validate_oids_error_total
          Gitlab::Metrics::Lfs::ErrorRate[:validate_oids_error_total].increment
        end
      end

      private

      def prometheus
        Gitlab::Metrics
      end

      class ErrorRate
        include Lfs

        private

        def counter_name
          [COUNTER_PREFIX, name].join('_').to_sym
        end

        def numerator_counter
          prometheus.counter(counter_name, "Number of error measurements for #{name}")
        end
      end
    end
  end
end
