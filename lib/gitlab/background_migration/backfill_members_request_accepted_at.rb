# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillMembersRequestAcceptedAt < BatchedMigrationJob
      operation_name :backfill_members_request_accepted_at
      scope_to ->(relation) {
        relation.where(requested_at: nil)
                .where(invite_token: nil)
                .where(invite_accepted_at: nil)
                .where(request_accepted_at: nil)
      }
      feature_category :groups_and_projects

      def perform
        each_sub_batch do |sub_batch|
          members_to_update = sub_batch.map do |member|
            member.attributes.merge(request_accepted_at: member.created_at)
          end

          Member.upsert_all(members_to_update, unique_by: :id, update_only: [:request_accepted_at])
        end
      end
    end
  end
end
