# frozen_string_literal: true

module Import
  module BulkImports
    class SourceUsersAttributesWorker
      include ApplicationWorker

      idempotent!
      data_consistency :sticky
      feature_category :importers
      sidekiq_options retry: 7, dead: false
      worker_has_external_dependencies!

      PERFORM_DELAY = 1.minute

      def perform(bulk_import_id, final_execution = false)
        bulk_import = BulkImport.find_by_id(bulk_import_id)

        return unless bulk_import

        # When final_execution is true, the status of bulk_import is ignored
        # as it transitions to a completed status before the worker is executed
        return if bulk_import.completed? && !final_execution

        portables = bulk_import.entities.filter_map { |entity| entity.group || entity.project }

        root_ancestores = portables.map(&:root_ancestor).uniq

        options = {}
        options[:minimum_batch_size] = 1 if final_execution

        root_ancestores.each do |root_ancestor|
          UpdateSourceUsersService.new(namespace: root_ancestor, bulk_import: bulk_import, **options).execute
        end

        self.class.perform_in(PERFORM_DELAY, bulk_import_id, false) unless final_execution
      end
    end
  end
end
