namespace :ci do
  namespace :cleanup do
    desc "GitLab CI | Clean running builds"
    task builds: :environment do
      Ci::Build.running.update_all(status: 'canceled')
    end

    desc 'GitLab CI | Clean orphan job artifact files'
    task orphan_job_artifact_files: :gitlab_environment do
      warn_user_is_not_gitlab

      cleaner = Gitlab::OrphanJobArtifactFiles::Cleanup.new(limit: limit, dry_run: dry_run?, niceness: niceness, logger: logger)
      cleaner.run!

      if dry_run?
        logger.info "To clean up these files run this command with DRY_RUN=false"
      end
    end

    def limit
      ENV['LIMIT']&.to_i
    end

    def dry_run?
      ENV['DRY_RUN'] != 'false'
    end

    def niceness
      ENV['NICENESS']
    end

    def logger
      @logger ||= Logger.new(STDOUT)
    end
  end
end
