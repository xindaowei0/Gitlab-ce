# frozen_string_literal: true

module Import
  class ImportFileCleanupService
    LAST_MODIFIED = 72.hours
    BATCH_SIZE = 100

    def execute
      Gitlab::Metrics.measure(:import_file_cleanup) do
        clean_up_import_files
      end
    end

    private

    def clean_up_import_files
      ImportExportUpload
        .with_import_file
        .updated_before(LAST_MODIFIED.ago)
        .each_batch(of: BATCH_SIZE) do |batch, _index|
        batch.each do |upload|
          upload.remove_import_file!
          upload.save!

          logger.info(
            message: 'Removed ImportExportUpload import_file',
            project_id: upload.project_id,
            group_id: upload.group_id
          )
        end
      end
    end

    def logger
      @logger ||= ::Import::Framework::Logger.build
    end
  end
end
