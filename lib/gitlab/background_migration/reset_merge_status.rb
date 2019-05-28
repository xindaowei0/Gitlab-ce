# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class ResetMergeStatus
      def perform(from_id, to_id)
        relation = MergeRequest.where(id: from_id..to_id, state: 'opened', merge_status: 'can_be_merged')
        relation.update_all(state: 'unchecked')
      end
    end
  end
end
