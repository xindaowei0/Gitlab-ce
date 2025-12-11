# frozen_string_literal: true

module WorkItems
  module UnifiedAssociations
    class MigrationStatus
      CACHE_EXPIRATION = 12.hours
      LABEL_MIGRATION = 'MigrateEpicLabelLinksToWorkItems'

      def self.use_work_items_for_labels?
        migration_finished?(LABEL_MIGRATION)
      end

      private_class_method def self.migration_finished?(job_class)
        cache_key = "work_items:unified_associations:#{job_class}"

        Gitlab::SafeRequestStore.fetch(cache_key) do
          Rails.cache.fetch(cache_key, expires_in: CACHE_EXPIRATION) do
            migration = Gitlab::Database::BackgroundMigration::BatchedMigration
              .for_job_class(job_class)
              .first

            next false unless migration.present?

            migration.finished? || migration.finalized?
          end
        end
      end
    end
  end
end
