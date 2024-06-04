# frozen_string_literal: true

module Ci
  module PendingBuilds
    class UpdateGroupWorker
      include ApplicationWorker
      include PipelineBackgroundQueue

      BATCH_SIZE = 500
      BATCH_QUIET_PERIOD = 5.seconds

      data_consistency :always
      idempotent!

      def perform(group_id, update_params)
        ::Group.find_by_id(group_id).try do |group|
          update_pending_builds(group, update_params.deep_symbolize_keys)
        end
      end

      private

      def update_pending_builds(group, update_params)
        ::Ci::UpdatePendingBuildService.new(group, update_params).execute

        group.descendants.each_batch(of: BATCH_SIZE) do |subgroups|
          subgroups.each do |subgroup|
            ::Ci::UpdatePendingBuildService.new(subgroup, update_params_for_group(subgroup, update_params)).execute
          end

          sleep BATCH_QUIET_PERIOD
        end
      end

      def update_params_for_group(group, update_params)
        # Use the specific namespace_id and namespace_traversal_ids for subgroups if specified
        update_params[:namespace_id] = group.id if update_params.key?(:namespace_id)
        update_params[:namespace_traversal_ids] = group.traversal_ids if update_params.key?(:namespace_traversal_ids)

        update_params
      end
    end
  end
end
