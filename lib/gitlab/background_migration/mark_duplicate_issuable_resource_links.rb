# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class MarkDuplicateIssuableResourceLinks < BatchedMigrationJob
      operation_name :mark_de_duplicated_issuable_links_as_unique
      scope_to ->(relation) { relation.order(:issue_id, :link, :created_at) }
      feature_category :database

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .select(:issue_id, :link)
            .group(:issue_id, :link)
            .having('count(*) > 1')
            .each do |dup|
              ids = sub_batch
                .select(:id)
                .where(issue_id: dup.issue_id, link: dup.link)
                .order(:created_at)
                .pluck(:id)

              first = ids.shift # We take the first record created as the correct one and mark the others as duplicates
              sub_batch.where(id: ids).update_all(is_unique: false)
              sub_batch.update(first, is_unique: true)
            end
        end
      end
    end
  end
end
