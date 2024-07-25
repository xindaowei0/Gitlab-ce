# frozen_string_literal: true

module Namespaces
  class RemoveDormantMembersWorker
    include ApplicationWorker
    include LimitedCapacity::Worker

    feature_category :seat_cost_management
    data_consistency :sticky
    urgency :low

    idempotent!

    MAX_RUNNING_JOBS = 6

    def perform_work
      return unless ::Gitlab::Saas.feature_available?(:gitlab_com_subscriptions)

      namespace = find_next_namespace
      return unless namespace

      remove_dormant_members(namespace)
    end

    def remaining_work_count(*_args)
      namespaces_requiring_dormant_member_removal(max_running_jobs + 1).count
    end

    def max_running_jobs
      return 0 unless ::Feature.enabled?(:limited_capacity_dormant_member_removal) # rubocop: disable Gitlab/FeatureFlagWithoutActor -- not required

      MAX_RUNNING_JOBS
    end

    private

    # rubocop: disable CodeReuse/ActiveRecord -- LimitedCapacity::Worker
    def find_next_namespace
      NamespaceSetting.transaction do
        namespace_setting = namespaces_requiring_dormant_member_removal
          .preload(:namespace)
          .order("last_dormant_member_review_at ASC NULLS FIRST")
          .lock('FOR UPDATE SKIP LOCKED')
          .first

        next unless namespace_setting

        # Update the last_dormant_member_review_at so the same namespace isn't picked up in parallel
        namespace_setting.update_column(:last_dormant_member_review_at, Time.current)

        namespace_setting.namespace
      end
    end

    def namespaces_requiring_dormant_member_removal(limit = 1)
      NamespaceSetting
        .where(remove_dormant_members: true)
        .where('last_dormant_member_review_at < ? OR last_dormant_member_review_at IS NULL', 18.hours.ago)
        .limit(limit)
    end

    def remove_dormant_members(namespace)
      # Find direct members in this group that are dormant:
      GroupMember.where(member_namespace: namespace).dormant.delete_all

      # Find direct members of subgroups that are dormant:
      Namespace.where("traversal_ids[1] = ?", namespace.id).where(type: 'Group').each_batch do |subgroups|
        GroupMember.where(member_namespace: subgroups).dormant.delete_all
      end

      # Find direct members of projects in this group that are dormant
      ProjectMember.where(member_namespace: namespace).dormant.delete_all

      # Find direct members of projects in subgroups that are dormant
      Namespace.where("traversal_ids[1] = ?", namespace.id).where(type: 'Project').each_batch do |project_namespaces|
        ProjectMember.where(member_namespace: project_namespaces).dormant.delete_all
      end
    end
    # rubocop: enable CodeReuse/ActiveRecord
  end
end
