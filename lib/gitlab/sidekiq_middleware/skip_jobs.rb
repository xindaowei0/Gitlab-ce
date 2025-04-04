# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    class SkipJobs
      DELAY = ENV.fetch("SIDEKIQ_DEFER_JOBS_DELAY", 5.minutes)
      RUN_FEATURE_FLAG_PREFIX = "run_sidekiq_jobs"
      DROP_FEATURE_FLAG_PREFIX = "drop_sidekiq_jobs"

      DatabaseHealthStatusChecker = Struct.new(:id, :job_class_name)

      SKIPPED_JOBS_COUNTER = :sidekiq_jobs_skipped_total
      DEFERRED_JOBS = :sidekiq_deferred_jobs

      def initialize
        @metrics = init_metrics
      end

      # This middleware decides whether a job is dropped, deferred or runs normally.
      # In short:
      #   - `drop_sidekiq_jobs_#{worker_name}` FF enabled (disabled by default) --> drops the job
      #   - `run_sidekiq_jobs_#{worker_name}` FF disabled (enabled by default) --> defers the job
      #
      # DROPPING JOBS
      # A job is dropped when `drop_sidekiq_jobs_#{worker_name}` FF is enabled. This FF is disabled by default for
      # all workers. Dropped jobs are completely ignored and not requeued for future processing.
      #
      # DEFERRING JOBS
      # Deferred jobs are rescheduled to perform in the future.
      # There are 2 scenarios under which this middleware defers a job:
      # 1. When run_sidekiq_jobs_#{worker_name} FF is disabled. This FF is enabled by default
      #    for all workers.
      # 2. Gitlab::Database::HealthStatus, on evaluating the db health status if it returns any indicator
      #    with stop signal, the jobs will be delayed by 'x' seconds (set in worker).
      #
      # Dropping jobs takes higher priority over deferring jobs. For example, when `drop_sidekiq_jobs` is enabled and
      # `run_sidekiq_jobs` is disabled, it results to jobs being dropped.
      def call(worker, job, _queue)
        # ActiveJobs have wrapped class stored in 'wrapped' key
        resolved_class = job['wrapped']&.safe_constantize || worker.class
        @worker_class = resolved_class
        @job = job

        if drop_job?
          drop_job!
          return
        elsif !!defer_job?
          defer_job!
          return
        end

        job.delete('deferred') if job['deferred']

        yield
        decrement_defer_metrics
      end

      private

      def defer_job?
        if !run_job_by_ff?
          @delay = DELAY
          @deferred_by = :feature_flag
          true
        elsif defer_job_by_database_health_signal?
          @delay = @worker_class.database_health_check_attrs[:delay_by]
          @deferred_by = :database_health_check
          true
        end
      end

      # always returns true by default for all workers unless the FF is specifically disabled, e.g. during an incident
      def run_job_by_ff?
        global = Feature.enabled?(
          :"#{RUN_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          Feature.current_request,
          type: :worker,
          default_enabled_if_undefined: true
        )

        unless global
          @actor = :global
          return false
        end

        # If the global FF run_sidekiq_jobs_Worker is enabled,
        # we check whether the FF is disabled selectively by user/namespace/project.
        # The FF checks below need to have `opt_out` value instead of true/false
        # in order for the specific user/namespace/project jobs to be deferred.
        by_user = current_context['meta.user_id'] && Feature.enabled?(
          :"#{RUN_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          User.actor_from_id(current_context['meta.user_id']), # use actor_from_id to avoid DB calls
          type: :worker,
          default_enabled_if_undefined: true
        )

        if by_user == false
          @actor = :user
          return false
        end

        by_namespace = current_context['meta.root_namespace_id'] && Feature.enabled?(
          :"#{RUN_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          Namespace.actor_from_id(current_context['meta.root_namespace_id']),
          type: :worker,
          default_enabled_if_undefined: true
        )

        if by_namespace == false
          @actor = :namespace
          return false
        end

        by_project = current_context['meta.project_id'] && Feature.enabled?(
          :"#{RUN_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          Project.actor_from_id(current_context['meta.project_id']),
          type: :worker,
          default_enabled_if_undefined: true
        )

        if by_project == false
          @actor = :project
          return false
        end

        true
      end

      def defer_job_by_database_health_signal?
        # ActionMailer's ActiveJob pushes a job hash with class: ActiveJob::QueueAdapters::SidekiqAdapter::JobWrapper
        # which won't be having :defer_on_database_health_signal? defined
        unless @worker_class.respond_to?(:defer_on_database_health_signal?) &&
            @worker_class.defer_on_database_health_signal?
          return false
        end

        health_check_attrs = @worker_class.database_health_check_attrs

        tables, schema = health_check_attrs.values_at(:tables, :gitlab_schema)

        if health_check_attrs[:block].respond_to?(:call)
          schema, tables = health_check_attrs[:block].call(@job['args'], schema, tables)
        end

        job_base_model = Gitlab::Database.schemas_to_base_models[schema].first

        health_context = Gitlab::Database::HealthStatus::Context.new(
          DatabaseHealthStatusChecker.new(@job['jid'], @worker_class.name),
          job_base_model.connection,
          tables
        )

        Gitlab::Database::HealthStatus.evaluate(health_context).any?(&:stop?)
      end

      def drop_job?
        global = Feature.enabled?(
          :"#{DROP_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          Feature.current_request,
          type: :worker,
          default_enabled_if_undefined: false
        )

        if global
          @actor = :global
          return true
        end

        by_user = current_context['meta.user_id'] && Feature.enabled?(
          :"#{DROP_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          User.actor_from_id(current_context['meta.user_id']), # use actor_from_id to avoid DB calls
          type: :worker,
          default_enabled_if_undefined: false
        )

        if by_user
          @actor = :user
          return true
        end

        by_namespace = current_context['meta.root_namespace_id'] && Feature.enabled?(
          :"#{DROP_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          Namespace.actor_from_id(current_context['meta.root_namespace_id']),
          type: :worker,
          default_enabled_if_undefined: false
        )

        if by_namespace
          @actor = :namespace
          return true
        end

        by_project = current_context['meta.project_id'] && Feature.enabled?(
          :"#{DROP_FEATURE_FLAG_PREFIX}_#{@worker_class.name}",
          Project.actor_from_id(current_context['meta.project_id']),
          type: :worker,
          default_enabled_if_undefined: false
        )

        if by_project
          @actor = :project
          return true
        end

        false
      end

      def current_context
        Gitlab::ApplicationContext.current
      end

      def drop_job!
        # no-op, not doing anything with the job
        @job['dropped'] = true
        @job['dropped_by_actor'] = @actor
        @metrics.fetch(SKIPPED_JOBS_COUNTER).increment({
          worker: @worker_class.name,
          action: "dropped",
          reason: "feature_flag",
          actor: @actor.to_s,
          feature_category: @worker_class.get_feature_category.to_s
        })
      end

      def defer_job!
        # Referred in job_logger's 'log_job_done' method to compute proper 'job_status'
        @job['deferred'] = true
        @job['deferred_by'] = @deferred_by
        @job['deferred_by_actor'] = @actor
        @job['deferred_count'] ||= 0
        @job['deferred_count'] += 1

        @worker_class.deferred(@job['deferred_count'], @deferred_by).perform_in(@delay, *@job['args'])
        increment_defer_metrics
      end

      def increment_defer_metrics
        @metrics.fetch(SKIPPED_JOBS_COUNTER).increment({
          worker: @worker_class.name,
          action: "deferred",
          reason: @deferred_by.to_s,
          actor: @actor.to_s,
          feature_category: @worker_class.get_feature_category.to_s
        })

        return unless @job['deferred_count'] && @job['deferred_count'] == 1

        @metrics.fetch(DEFERRED_JOBS).increment({ worker: @worker_class.name }, 1)
      end

      def decrement_defer_metrics
        return unless @job['deferred_count'] && @job['deferred_count'] > 0

        @metrics.fetch(DEFERRED_JOBS).decrement({ worker: @worker_class.name }, 1)
      end

      def init_metrics
        {
          SKIPPED_JOBS_COUNTER => Gitlab::Metrics.counter(SKIPPED_JOBS_COUNTER, 'The number of skipped jobs'),
          DEFERRED_JOBS => Gitlab::Metrics.gauge(DEFERRED_JOBS,
            'The number of jobs in ScheduledSet deferred by SkipJobs middleware')
        }
      end
    end
  end
end
