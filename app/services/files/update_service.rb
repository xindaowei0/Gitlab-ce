# frozen_string_literal: true

module Files
  class UpdateService < Files::BaseService
    def create_commit!
      transformer = Lfs::FileTransformer.new(project, repository, @branch_name, start_branch_name: @start_branch)

      result = transformer.new_file(@file_path, @file_content)

      create_transformed_commit(result.content)
    end

    def create_transformed_commit(content_or_lfs_pointer)
      repository.update_file(
        current_user,
        @file_path,
        content_or_lfs_pointer,
        message: @commit_message,
        branch_name: @branch_name,
        previous_path: @previous_path,
        author_email: @author_email,
        author_name: @author_name,
        start_project: @start_project,
        start_branch_name: @start_branch,
        execute_filemode: @execute_filemode
      )
    end

    private

    def validate!
      super

      handle_fork_divergence!

      if file_has_changed?(@file_path, @last_commit_sha)
        raise FileChangedError, _('You are attempting to update a file that has changed since you started editing it.')
      end
    end

    def handle_fork_divergence!
      return unless fork_divergence_checker.diverged?

      if fork_divergence_checker.editing_existing_branch?
        raise ForkDivergedError,
          _("Can't edit this file. The fork and upstream project have diverged. Edit the file on the fork.")
      else
        log_fork_divergence_with_new_branch
      end
    end

    def log_fork_divergence_with_new_branch
      Gitlab::AppLogger.info(
        message: 'Creating new branch from diverged fork',
        project_id: project.id,
        target_project_id: @target_project.id,
        start_branch: @start_branch,
        new_branch: @branch_name,
        fork_sha: fork_divergence_checker.fork_commit&.sha,
        upstream_sha: fork_divergence_checker.upstream_commit&.sha,
        user_id: current_user&.id
      )
    end

    def fork_divergence_checker
      @fork_divergence_checker ||= ForkDivergenceChecker.new(
        project: project,
        target_project: @target_project,
        start_branch: @start_branch,
        original_branch: @start_branch
      )
    end
  end
end
