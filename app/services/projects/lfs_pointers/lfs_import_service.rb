# frozen_string_literal: true

# This service is responbible of managing the retrieval of the lfs objects
# to download and perform the download.
module Projects
  module LfsPointers
    class LfsImportService < BaseService
      def execute
        return success unless project&.lfs_enabled?

        lfs_objects_to_download = LfsObjectDownloadListService.new(project).execute

        lfs_objects_to_download.each do |lfs_download_object|
          LfsDownloadService.new(project, lfs_download_object).execute
        end

        success
      rescue => e
        error(e.message)
      end
    end
  end
end
