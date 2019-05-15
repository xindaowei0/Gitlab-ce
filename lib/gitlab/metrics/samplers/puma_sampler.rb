# frozen_string_literal: true

require 'puma/state_file'

module Gitlab
  module Metrics
    module Samplers
      class PumaSampler < BaseSampler
        def initialize(interval)
          super(interval)
        end

        def metrics
          @metrics ||= init_metrics
        end

        def init_metrics
          {
            puma_workers:        ::Gitlab::Metrics.gauge(:puma_workers, 'Puma workers'),
            puma_booted_workers: ::Gitlab::Metrics.gauge(:puma_booted_workers, 'Puma booted workers'),
            puma_old_workers:    ::Gitlab::Metrics.gauge(:puma_old_workers, 'Puma old workers'),
            puma_phase:          ::Gitlab::Metrics.gauge(:puma_phase, 'Puma phase'),
            puma_backlog:        ::Gitlab::Metrics.gauge(:puma_backlog, 'Puma backlog'),
            puma_running:        ::Gitlab::Metrics.gauge(:puma_running, 'Puma running'),
            puma_pool_capacity:  ::Gitlab::Metrics.gauge(:puma_pool_capacity, 'Puma pool capacity'),
            puma_max_threads:    ::Gitlab::Metrics.gauge(:puma_max_threads, 'Puma maximum number of threads')
          }
        end

        def sample
          json_stats = puma_stats
          return unless json_stats

          stats = JSON.parse(json_stats)

          if cluster?(stats)
            sample_cluster(stats)
          else
            sample_single_worker(stats)
          end
        end

        private

        def puma_stats
          Puma.stats
        rescue NoMethodError
          Rails.logger.info "PumaSampler: stats are not available yet, waiting for Puma to boot"
          nil
        end

        def sample_cluster(stats)
          set_master_metrics(stats)

          stats['worker_status'].each do |worker|
            labels = { worker: "worker_#{worker['index']}" }

            metrics[:puma_phase].set(labels, worker['phase'])
            set_worker_metrics(worker['last_status'], labels)
          end
        end

        def sample_single_worker(stats)
          set_worker_metrics(stats)
        end

        def cluster?(stats)
          stats['worker_status'].present?
        end

        def set_master_metrics(stats)
          labels = { worker: "master" }

          metrics[:puma_workers].set(labels, stats['workers'])
          metrics[:puma_booted_workers].set(labels, stats['booted_workers'])
          metrics[:puma_old_workers].set(labels, stats['old_workers'])
          metrics[:puma_phase].set(labels, stats['phase'])
        end

        def set_worker_metrics(stats, labels = {})
          metrics[:puma_backlog].set(labels, stats['backlog'])
          metrics[:puma_running].set(labels, stats['running'])
          metrics[:puma_pool_capacity].set(labels, stats['pool_capacity'])
          metrics[:puma_max_threads].set(labels, stats['max_threads'])
        end
      end
    end
  end
end
