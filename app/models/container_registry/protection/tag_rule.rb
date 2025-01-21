# frozen_string_literal: true

module ContainerRegistry
  module Protection
    class TagRule < ApplicationRecord
      self.table_name = 'container_registry_protection_tag_rules'

      ACCESS_LEVELS = Gitlab::Access.sym_options_with_admin.slice(:maintainer, :owner, :admin).freeze

      enum :minimum_access_level_for_delete, ACCESS_LEVELS, prefix: true
      enum :minimum_access_level_for_push, ACCESS_LEVELS, prefix: true

      belongs_to :project, inverse_of: :container_registry_protection_tag_rules

      validates :minimum_access_level_for_delete, :minimum_access_level_for_push, presence: true
      validates :tag_name_pattern, presence: true, uniqueness: { scope: :project_id }, length: { maximum: 100 }
      validates :tag_name_pattern, untrusted_regexp: true

      scope :for_actions_and_access, ->(actions, access_level) {
        conditions = []
        conditions << arel_table[:minimum_access_level_for_push].gt(access_level) if actions.include?('push')
        conditions << arel_table[:minimum_access_level_for_delete].gt(access_level) if actions.include?('delete')

        where(conditions.reduce(:or))
      }

      def self.exist_for_project_id_and_tags(project_id, tags)
        return [] if project_id.blank? || tags.blank?

        cte_query = select('*')
          .from(sanitize_sql_array(['unnest(ARRAY[:tags]::text[]) AS tags(name)', { tags: tags }]))

        cte = Gitlab::SQL::CTE.new(:tags_cte, cte_query)

        exsits_subquery = select(1)
          .where("name ILIKE #{::Gitlab::SQL::Glob.to_like('tag_name_pattern')}")
          .where(project_id: project_id)
          .limit(1)

        with(cte.to_arel)
          .where(sanitize_sql_array(['EXISTS(?)', exsits_subquery]))
          .from(cte.table)
          .limit(::Projects::ContainerRepository::Gitlab::CleanupTagsService::TAGS_PAGE_SIZE)
          .pluck(:name)
      end

      def push_restricted?(access_level)
        Gitlab::Access.sym_options_with_admin[minimum_access_level_for_push.to_sym] > access_level
      end

      def delete_restricted?(access_level)
        Gitlab::Access.sym_options_with_admin[minimum_access_level_for_delete.to_sym] > access_level
      end
    end
  end
end
