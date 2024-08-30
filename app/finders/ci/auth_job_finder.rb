# frozen_string_literal: true
module Ci
  class AuthJobFinder
    AuthError = Class.new(StandardError)
    NotRunningJobError = Class.new(AuthError)
    ErasedJobError = Class.new(AuthError)
    DeletedProjectError = Class.new(AuthError)

    def initialize(token:)
      @token = token
    end

    def execute!
      find_job_by_token.tap do |job|
        next unless job

        validate_job!(job)

        job.user.set_ci_job_token_scope!(job) if job.user
      end
    end

    def execute
      execute!
    rescue AuthError
    end

    private

    attr_reader :token

    def find_job_by_token
      ::Ci::Build.find_by_token(token)
    end

    def validate_job!(job)
      validate_running_job!(job)
      validate_job_not_erased!(job)
      validate_project_presence!(job)

      log_successful_job_auth(job)
      true
    end

    def validate_running_job!(job)
      return if job.running?

      log_job_not_running(job)
      raise NotRunningJobError, 'Job is not running'
    end

    def validate_job_not_erased!(job)
      return unless job.erased?

      log_job_erased(job)
      raise ErasedJobError, 'Job has been erased!'
    end

    def validate_project_presence!(job)
      return unless job.project.nil? || job.project.pending_delete?

      log_job_project_deleted(job)
      raise DeletedProjectError, 'Project has been deleted!'
    end

    def log_job_not_running(job)
      log_attempt(job, { message: 'job not running' })
    end

    def log_job_erased(job)
      log_attempt(job, { message: 'job erased' })
    end

    def log_job_project_deleted(job)
      log_attempt(job, { message: 'job found but project is undergoing deletion' })
    end

    def log_successful_job_auth(job)
      log_attempt(job, { message: 'job token auth successful', success: true })
    end

    def log_attempt(job, info)
      Gitlab::AppLogger.info({
        class: self.class,
        token_type: 'job token',
        job_id: job.id,
        user_id: job.user_id,
        project_id: job.project_id,
        success: false
      }.merge(info))
    end
  end
end
