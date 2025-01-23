# frozen_string_literal: true

module Ci
  module Pipelines
    class ModificationService
      include Gitlab::Utils::StrongMemoize

      def initialize(pipeline, current_user)
        @current_user = current_user
        @pipeline = pipeline

        raise ArgumentError, "Pipeline must be persisted for this service to be used" unless pipeline.persisted?
      end

      def add_job(job, &block)
        return validate_add_job unless can_add_job?

        ::Ci::Pipelines::AddJobService.new(pipeline).execute!(job, &block)
      end

      def can_retry_job?
        validate_retry_job.success?
      end
      alias_method :can_add_job?, :can_retry_job?

      def retry_job(job, variables: [])
        return validate_retry_job unless can_retry_job?

        Ci::RetryJobService.new(project, current_user).execute(job, variables: variables)
      end

      def can_retry_all_failed_jobs?
        validate_retry_all_failed_jobs.success?
      end

      def retry_all_failed_jobs
        return validate_retry_all_failed_jobs unless can_retry_all_failed_jobs?

        Ci::RetryPipelineService.new(project, current_user).execute(pipeline)
      end

      private

      attr_reader :pipeline, :current_user

      delegate :project, to: :pipeline

      def validate_retry_job
        return arched_pipeline_error if archived?
        return too_many_jobs_error if exceeds_size?(pipeline.statuses.size + 1)

        ServiceResponse.success
      end
      strong_memoize_attr :validate_retry_job
      alias_method :validate_add_job, :validate_retry_job

      def validate_retry_all_failed_jobs
        return arched_pipeline_error if archived?
        return too_many_jobs_error if exceeds_size?(pipeline.statuses.size + pipeline.retryable_builds)

        ServiceResponse.success
      end
      strong_memoize_attr :validate_retry_all_failed_jobs

      def archived?
        cutoff = Gitlab::CurrentSettings.current_application_settings.archive_builds_older_than
        cutoff.present? && created_at.before?(cutoff)
      end

      def exceeds_size?(value)
        project.actual_limits.exceeded?(:ci_pipeline_size, value)
      end

      def arched_pipeline_error
        ServiceResponse.error(message: 'Archived pipeline')
      end

      def too_many_jobs_error
        ServiceResponse.error(message: 'Too many jobs')
      end
    end
  end
end
