# frozen_string_literal: true

class RemoveExpiredMembersWorker # rubocop:disable Scalability/IdempotentWorker
  include ApplicationWorker

  data_consistency :always

  include CronjobQueue

  feature_category :system_access
  worker_resource_boundary :cpu

  # rubocop: disable CodeReuse/ActiveRecord,Rails/FindEach
  # we do not use find_each here since batching forces an "order by id" to get the batch counts and offsets
  # using .each with our own batch allows aborting the index scan once the LIMIT is hit, making the initial
  # count query faster
  def perform
    Member.expired.includes(:user, :source).order(expires_at: :desc).limit(1000).each do |member|
      process_member(member)
    end
  end

  def process_member(member)
    context = {
      user: member.user,
      # The ApplicationContext will reject type-mismatches. So a GroupMemeber will only populate `namespace`.
      # while a `ProjectMember` will populate `project
      project: member.source,
      namespace: member.source
    }
    with_context(context) do
      Members::DestroyService.new.execute(member, skip_authorization: true)

      expired_user = member.user

      if expired_user.project_bot?
        Users::DestroyService.new(nil).execute(expired_user, skip_authorization: true)
      end
    end
  rescue StandardError => ex
    logger.error("Expired Member ID=#{member.id} cannot be removed - #{ex}")
    Gitlab::ErrorTracking.track_and_raise_for_dev_exception(ex)
  end
  # rubocop: enable CodeReuse/ActiveRecord,Rails/FindEach
end
