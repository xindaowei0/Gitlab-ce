# frozen_string_literal: true

module AntiAbuse
  class BannedUserProjectDeletionCronWorker # rubocop:disable Scalability/IdempotentWorker -- running multiple times might flood queues
    include ApplicationWorker

    include CronjobQueue

    DELAY = 20

    # Ensure we don't overlap jobs by dividing the cron frequency by the delay
    MAX_SCHEDULED = 1.day.to_i / DELAY

    LimitExceededError = Class.new(StandardError)

    feature_category :instance_resiliency
    data_consistency :sticky

    def initialize
      @processed_user_ids = Set.new
    end

    def perform
      scheduled = 0
      current_user_id = nil

      banned_users_query.find_in_batches(batch_size: 1000) do |users| # rubocop: disable CodeReuse/ActiveRecord -- needed for batching
        user_ids = users.map(&:id).sort

        projects_query(user_ids).find_in_batches(batch_size: 500) do |projects| # rubocop: disable CodeReuse/ActiveRecord -- needed for batching
          raise LimitExceededError if scheduled >= MAX_SCHEDULED

          projects = projects.sort_by(&:creator_id)

          projects.each_with_index do |project, index|
            current_user_id ||= project.creator_id
            if current_user_id != project.creator_id
              processed_user_ids << current_user_id
              current_user_id = project.creator_id
            end

            with_context(project: project) do
              AntiAbuse::BannedUserProjectDeletionWorker.perform_in(index * DELAY, project.id)
              log_event(project)
            end

            scheduled += 1
          end
        end
        processed_user_ids.merge(user_ids)
      end

    rescue LimitExceededError
      # no op
    ensure
      update_processed_users!
    end

    private

    attr_accessor :processed_user_ids

    def banned_users_query
      Users::BannedUser.created_before(60.days.ago).without_deleted_projects
    end

    def update_processed_users!
      return if processed_user_ids.empty?

      Users::BannedUser.by_ids(processed_user_ids).update_all(projects_deleted: true)
    end

    def projects_query(user_ids)
      Project.without_deleted.created_by(user_ids).by_ids(owned_project_ids(user_ids))
    end

    def owned_project_ids(user_ids)
      ProjectAuthorization.owned_by(user_ids).map(&:project_id)
    end

    def log_event(project)
      Gitlab::AppLogger.info(
        class: self.class.name,
        message: "Banned user project scheduled for deletion",
        project_id: project.id,
        full_path: project.full_path,
        banned_user_id: project.creator_id
      )
    end
  end
end
