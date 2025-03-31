# frozen_string_literal: true

module BulkImports
  class ConfigurationPurgeWorker
    include ApplicationWorker

    feature_category :importers
    deduplicate :until_executing
    data_consistency :sticky

    idempotent!

    def perform(entity_id)
      bulk_import = ::BulkImports.find_by_id(entity_id)

      return unless bulk_import && bulk_import.completed?

      begin
        bulk_import.purge_configuration!
      rescue ActiveRecord::RecordNotDestroyed => e
        Gitlab::ErrorTracking.track_exception(
          e,
          {
            message: "Failed to purge bulk import configuration due to validation errors"
          }.merge(logger.default_attributes)
        )
      end
    end
  end
end
