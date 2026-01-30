# frozen_string_literal: true

module Gitlab
  module Repositories
    class RefCacheUpdateService
      def initialize(repository, changes)
        @repository = repository
        @changes = changes
      end

      def execute
        return unless Feature.enabled?(:ref_cache_with_rebuild_queue, repository.project)
        return unless repository.project

        update_branch_refs if changes.includes_branches?
        update_tag_refs if changes.includes_tags?
      end

      private

      attr_reader :repository, :changes

      def update_branch_refs
        changes.branch_changes.each do |change|
          ref_name = change[:ref]
          deleted = Gitlab::Git.blank_ref?(change[:newrev])

          repository.incremental_ref_cache_update(ref_name, deleted)
        end
      end

      def update_tag_refs
        changes.tag_changes.each do |change|
          ref_name = change[:ref]
          deleted = Gitlab::Git.blank_ref?(change[:newrev])

          repository.incremental_ref_cache_update(ref_name, deleted)
        end
      end
    end
  end
end
