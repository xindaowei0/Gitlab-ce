# frozen_string_literal: true

module Gitlab
  module Ci
    module Tags
      class BulkInsert
        include Gitlab::Utils::StrongMemoize

        TAGGINGS_BATCH_SIZE = 1000
        TAGS_BATCH_SIZE = 500

        def self.bulk_insert_tags!(taggables)
          Gitlab::Ci::Tags::BulkInsert.new(taggables).insert!
        end

        def initialize(taggables)
          @taggables = taggables
        end

        def insert!
          return false if tag_list_by_taggable.empty?

          persist_build_tags!
        end

        private

        attr_reader :taggables

        def tag_list_by_taggable
          strong_memoize(:tag_list_by_taggable) do
            taggables.each.with_object({}) do |taggable, acc|
              tag_list = taggable.tag_list
              next unless tag_list

              acc[taggable] = tag_list
            end
          end
        end

        def persist_build_tags!
          all_tags = tag_list_by_taggable.values.flatten.uniq.reject(&:blank?)
          tag_records_by_name = create_tags(all_tags).index_by(&:name)
          taggings, ci_builds_tags = build_taggings_attributes(tag_records_by_name)
            .values_at(:taggings, :ci_builds_tags)

          return false if taggings.empty?

          taggings.each_slice(TAGGINGS_BATCH_SIZE) do |taggings_slice|
            ::Ci::Tagging.insert_all!(taggings_slice)
          end

          ::Ci::BuildTag.bulk_insert!(
            ci_builds_tags,
            validate: false,
            unique_by: [:tag_id, :build_id, :partition_id],
            batch_size: TAGGINGS_BATCH_SIZE,
            returns: :id
          )

          true
        end

        # rubocop: disable CodeReuse/ActiveRecord
        def create_tags(tags)
          existing_tag_records = ::Ci::Tag.where(name: tags).to_a
          missing_tags = detect_missing_tags(tags, existing_tag_records)
          return existing_tag_records if missing_tags.empty?

          missing_tags
            .map { |tag| { name: tag } }
            .each_slice(TAGS_BATCH_SIZE) do |tags_attributes|
              ::Ci::Tag.insert_all!(tags_attributes)
            end

          ::Ci::Tag.where(name: tags).to_a
        end
        # rubocop: enable CodeReuse/ActiveRecord

        def build_taggings_attributes(tag_records_by_name)
          accumulator = { taggings: [], ci_builds_tags: [] }

          taggables.each do |taggable|
            tag_list = tag_list_by_taggable[taggable]
            next unless tag_list

            tags = tag_records_by_name.values_at(*tag_list)
            tags.each do |tag|
              accumulator[:taggings] << tagging_attributes(tag, taggable)
              accumulator[:ci_builds_tags] << ci_builds_tags_records(tag, taggable)
            end
          end

          accumulator
        end

        def tagging_attributes(tag, taggable)
          {
            tag_id: tag.id,
            taggable_type: taggable.class.base_class.name,
            taggable_id: taggable.id,
            created_at: Time.current,
            context: 'tags'
          }
        end

        def ci_builds_tags_records(tag, taggable)
          ::Ci::BuildTag.new(
            tag_id: tag.id,
            build_id: taggable.id,
            partition_id: taggable.partition_id,
            project_id: taggable.project_id
          )
        end

        def detect_missing_tags(tags, tag_records)
          if tags.size != tag_records.size
            tags - tag_records.map(&:name)
          else
            []
          end
        end
      end
    end
  end
end
