# frozen_string_literal: true

module Gitlab
  module Database
    class DeduplicateCiTags
      TAGGING_BATCH_SIZE = 10_000
      TAG_BATCH_SIZE = 10_000

      def initialize(logger: nil, dry_run: false)
        @logger = logger
        @dry_run = dry_run
      end

      def execute
        logger&.info "DRY RUN:" if dry_run

        min_id = Arel::Nodes::NamedFunction.new('MIN', [::Ci::Tag.arel_table[:id]]).as(Arel.sql('id'))
        tags_grouped_by_name = ::Ci::Tag.group(:name)
        bad_tag_map = ::Ci::Tag
            .select(:id, :name)
            .id_not_in(tags_grouped_by_name.select(min_id))
            .pluck(:id, :name).to_h

        if bad_tag_map.empty?
          logger&.info "No duplicate tags found in ci database"
          return
        end

        logger&.info "Deduplicating #{bad_tag_map.count} #{'tag'.pluralize(bad_tag_map.count)} for ci database"

        bad_tag_ids = bad_tag_map.keys
        good_tag_ids = tags_grouped_by_name.select(:name, min_id).pluck(:name, min_id).to_h
        tag_remap = bad_tag_map.transform_values { |name| good_tag_ids[name] }
        deduplicate_ci_tags(bad_tag_ids, tag_remap)

        logger&.info 'Done'
      end

      private

      attr_accessor :logger, :dry_run

      class TempTaggings < ::Ci::ApplicationRecord
        self.table_name = :taggings
      end

      def deduplicate_ci_tags(bad_tag_ids, tag_remap)
        ::Ci::PendingBuild.each_batch do |batch|
          batch.each do |build|
            tag_ids = build.tag_ids

            next unless tag_ids.intersect?(bad_tag_ids)

            build.tag_ids = tag_ids.map { |tag_id| tag_remap.fetch(tag_id, tag_id) }
            build.save! unless dry_run
          end
        end

        deduplicate_ci_taggings(bad_tag_ids, tag_remap)

        ::Ci::Tag.include EachBatch
        ::Ci::Tag.id_in(bad_tag_ids).each_batch(of: TAG_BATCH_SIZE) do |batch|
          batch.delete_all unless dry_run
        end

        return if dry_run

        ::Ci::Tag.connection.exec_query("DROP INDEX IF EXISTS index_tags_on_name;")
        ::Ci::Tag.connection.exec_query("CREATE UNIQUE INDEX index_tags_on_name ON tags USING btree (name);")
      end

      def deduplicate_ci_taggings(bad_tag_ids, tag_remap)
        tagging_models = [::Ci::BuildTag, ::Ci::RunnerTagging, TempTaggings]

        tagging_models.each do |tagging_model|
          tagging_model.include EachBatch

          tagging_model.where(tag_id: bad_tag_ids).each_batch(of: TAGGING_BATCH_SIZE) do |batch|
            batch.each do |row|
              new_tag_id = tag_remap.fetch(row.tag_id)

              row.update_columns(tag_id: new_tag_id) unless dry_run
            end
          end
        end
      end
    end
  end
end

Gitlab::Database::DeduplicateCiTags.prepend_mod
