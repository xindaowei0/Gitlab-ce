# frozen_string_literal: true

module AuthorizedProjectUpdate
  # Service for finding the authorized_projects records of a user that needs addition or removal.
  #
  # Usage:
  #
  #     user = User.find_by(username: 'alice')
  #     service = AuthorizedProjectUpdate::FindRecordsDueForRefreshService.new(some_user)
  #     service.execute
  class FindRecordsDueForRefreshService
    def initialize(user, source: nil, incorrect_auth_found_callback: nil, missing_auth_found_callback: nil)
      @user = user
      @source = source
      @incorrect_auth_found_callback = incorrect_auth_found_callback
      @missing_auth_found_callback = missing_auth_found_callback
    end

    def execute
      fresh = fresh_access_levels_per_project

      # Projects that have more than one authorizations associated with
      # the user needs to be deleted.
      # The correct authorization is added to the ``add`` array in the
      # next stage.

      remove = projects_with_duplicates

      current = current_authorizations_per_project

      # rows not in the `fresh` list or with a different access level should be
      # removed.
      current.each do |project_id, access_level|
        next if fresh[project_id] && fresh[project_id] == access_level

        if incorrect_auth_found_callback
          incorrect_auth_found_callback.call(project_id, access_level)
        end

        remove << project_id
      end

      # rows not in the `current` list or with a different access level should be
      # added.

      add = []

      fresh.each do |project_id, access_level|
        next if current[project_id] && current[project_id] == access_level

        if missing_auth_found_callback
          missing_auth_found_callback.call(project_id, access_level)
        end

        add << {
          user_id: user.id,
          project_id: project_id,
          access_level: access_level
        }
      end

      [remove, add]
    end

    def needs_refresh?
      remove, add = execute

      remove.present? || add.present?
    end

    # rubocop: disable CodeReuse/ActiveRecord -- query specific to this service
    def fresh_access_levels_per_project
      fresh_authorizations
        .group(:project_id)
        .maximum(:access_level)
    end
    # rubocop: enable CodeReuse/ActiveRecord

    # rubocop: disable CodeReuse/ActiveRecord -- query specific to this service
    def current_authorizations_per_project
      current_authorizations
        .having('COUNT(project_id) = 1')
        .group(:project_id)
        .maximum(:access_level)
    end
    # rubocop: enable CodeReuse/ActiveRecord

    def current_authorizations
      @current_authorizations ||= user.project_authorizations
    end

    def fresh_authorizations
      Gitlab::ProjectAuthorizations.new(user).calculate
    end

    private

    attr_reader :user, :source, :incorrect_auth_found_callback, :missing_auth_found_callback

    # rubocop: disable CodeReuse/ActiveRecord -- query specific to this service
    def projects_with_duplicates
      @projects_with_duplicates ||= current_authorizations
                                    .select(:project_id)
                                    .group(:project_id)
                                    .having('COUNT(project_id) > 1')
                                    .map(&:project_id)
    end
    # rubocop: enable CodeReuse/ActiveRecord
  end
end
