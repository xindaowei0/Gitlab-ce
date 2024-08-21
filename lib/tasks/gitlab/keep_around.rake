# frozen_string_literal: true

namespace :gitlab do
  namespace :keep_around do
    desc "GitLab | Keep-around | Find all orphaned keep-around references for a project"
    task orphaned: :gitlab_environment do
      warn_user_is_not_gitlab

      project = find_project

      unless project
        logger.info Rainbow("Specify the project with PROJECT_ID={number} or PROJECT_PATH={namespace/project-name}").red
        exit
      end

      logger.info "Finding keep-around references"

      refs = project.repository.raw.list_refs(
        ["refs/#{::Repository::REF_KEEP_AROUND}/"],
        dynamic_timeout: ::Gitlab::GitalyClient.long_timeout
      ).each_with_object({}) do |ref, memo|
        memo[ref.target] = {
          keep_around: ref.name,
          count: 0
        }
      end

      logger.info "Found #{refs.count} keep-around references"

      logger.info "Checking pipeline shas"
      project.all_pipelines.find_each do |pipeline|
        add_match(refs, pipeline.sha)
        add_match(refs, pipeline.before_sha)
      end

      logger.info "Checking merge request shas"
      merge_requests = MergeRequest.from_and_to_forks(project)
      merge_requests.find_each do |merge_request|
        add_match(refs, merge_request.merge_commit_sha)
      end

      logger.info "Checking merge request diff shas"
      MergeRequestDiff.joins(:merge_request).merge(merge_requests).find_each do |diff|
        add_match(refs, diff.start_commit_sha)
        add_match(refs, diff.head_commit_sha)
        add_match(refs, diff.base_commit_sha)
      end

      logger.info "Checking diff note shas"
      DiffNote.where(project: project).find_each do |note|
        note.shas.each do |sha|
          add_match(refs, sha)
        end
      end

      logger.info "Checking note shas"
      DiffNote.where(project: project).where.not(commit_id: nil).find_each do |note|
        add_match(refs, note.commit_id)
      end

      logger.info "Checking sent notification shas"
      SentNotification.where(project: project).where.not(commit_id: nil).find_each do |notification|
        add_match(refs, notification.commit_id)
      end

      logger.info "Checking todo shas"
      Todo.where(project: project).where.not(commit_id: nil).find_each do |todo|
        add_match(refs, todo.commit_id)
      end

      logger.info "Summary:"
      logger.info "\tKeep-arounds: #{refs.count}"
      logger.info "\tPotentially orphaned: #{refs.values.count { |ref| ref[:count] < 1 }}"

      refs.values.first(100).each do |ref|
        logger.info "#{ref[:keep_around]}: #{ref[:count]} relations"
      end
    end

    def add_match(refs, sha)
      return unless refs[sha]

      refs[sha][:count] += 1
    end

    def find_project
      if ENV['PROJECT_ID']
        Project.find_by_id(ENV['PROJECT_ID']&.to_i)
      elsif ENV['PROJECT_PATH']
        Project.find_by_full_path(ENV['PROJECT_PATH'])
      end
    end
  end
end
