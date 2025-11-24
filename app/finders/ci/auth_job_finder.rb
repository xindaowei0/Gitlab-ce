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
      jwt_maybe_expired = ::Ci::JobToken::Jwt.decode_ignore_expiration(token)

      if jwt_maybe_expired&.job
        jwt = ::Ci::JobToken::Jwt.decode(token)
        job = jwt.job

        if job
          link_composite_identity!(jwt)
        else
          kill_expired_job!(jwt_maybe_expired.job)
        end
      else
        job = find_from_database_token
      end

      job
    end

    def link_composite_identity!(jwt)
      return unless jwt.scoped_user

      # We prefer not to use `link_from_job` when we have the JWT because
      # the JWT is the source of truth.
      ::Gitlab::Auth::Identity.fabricate(jwt.job.user)&.link!(jwt.scoped_user)
    end

    def find_from_database_token
      partition_id = ::Ci::Builds::TokenPrefix.decode_partition(token)
      job = ::Ci::Build.in_partition(partition_id).find_by_token(token) if partition_id.present?
      return job if job

      ::Ci::Build.find_by_token(token)
    end

    def validate_job!(job)
      validate_executing_job!(job)
      validate_job_not_erased!(job)
      validate_project_presence!(job)

      log_successful_job_auth(job)

      true
    end

    def validate_executing_job!(job)
      return if job.runner_ack_wait_status == :waiting

      raise NotRunningJobError, 'Job is not running' unless Ci::HasStatus::EXECUTING_STATUSES.include?(job.status)
    end

    def validate_job_not_erased!(job)
      raise ErasedJobError, 'Job has been erased!' if job.erased?
    end

    def validate_project_presence!(job)
      raise DeletedProjectError, 'Project has been deleted!' if job.project.nil? || job.project.pending_delete?
    end

    def log_successful_job_auth(job)
      Gitlab::AppLogger.info({
        class: self.class,
        job_id: job.id,
        job_user_id: job.user_id,
        job_project_id: job.project_id,
        message: "successful job token auth"
      }.merge(Gitlab::ApplicationContext.current))
    end

    def kill_expired_job!(job)
      return unless job
      return unless job.can_drop?(:token_expired)

      job.drop!(:token_expired)

      Gitlab::AppLogger.warn({
        class: self.class,
        job_id: job.id,
        job_user_id: job.user_id,
        job_project_id: job.project_id,
        message: "Job killed due to expired JWT token"
      }.merge(Gitlab::ApplicationContext.current))
    end
  end
end
