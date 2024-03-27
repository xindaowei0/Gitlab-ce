# frozen_string_literal: true

module Ci
  module ResourceGroups
    class AssignResourceFromResourceGroupService < ::BaseService
      def execute(resource_group)
        release_resource_from_stale_jobs(resource_group)

        free_resources = resource_group.resources.free.count
        resource_group_upcoming_processables = resource_group.upcoming_processables

        if free_resources == 0
          if resource_group_upcoming_processables.count > 0
            # if the resource group is still 'tied up' in other processables,
            #   and there are more upcoming processables
            # kick off the worker again for the current resource group
            respawn_assign_resource_worker(resource_group)
          end

          return
        end

        enqueue_upcoming_processables(free_resources, resource_group_upcoming_processables)
      end

      private

      def respawn_assign_resource_worker(resource_group)
        return if Feature.disabled?(:respawn_assign_resource_worker, project, type: :gitlab_com_derisk)

        Ci::ResourceGroups::AssignResourceFromResourceGroupWorker.perform_async(resource_group.id)
      end

      # rubocop: disable CodeReuse/ActiveRecord
      def enqueue_upcoming_processables(free_resources, resource_group_upcoming_processables)
        resource_group_upcoming_processables.take(free_resources).each do |upcoming|
          Gitlab::OptimisticLocking.retry_lock(upcoming, name: 'enqueue_waiting_for_resource') do |processable|
            processable.enqueue_waiting_for_resource
          end
        end
      end
      # rubocop: enable CodeReuse/ActiveRecord

      def release_resource_from_stale_jobs(resource_group)
        resource_group.resources.stale_processables.find_each do |processable|
          resource_group.release_resource_from(processable)
        end
      end
    end
  end
end
