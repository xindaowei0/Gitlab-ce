# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class MarkSingleIssuableResourceLinks < BatchedMigrationJob
      operation_name :mark_single_issuable_resource_links_as_unique
      scope_to ->(relation) { relation.order(:issue_id, :link, :created_at) }
      feature_category :database

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .select(:issue_id, :link)
            .group(:issue_id, :link)
            .having('count(*) = 1')
            .each do |dup|
              ids = sub_batch
                .select(:id)
                .where(issue_id: dup.issue_id, link: dup.link)
                .order(:created_at)
                .pluck(:id)

              first = ids.shift
              sub_batch.where(id: first).update!(is_unique: true)
            end
        end
      end
    end
  end
end
