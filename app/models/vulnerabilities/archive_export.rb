module Vulnerabilities
  class ArchiveExport < ApplicationRecord
    include FileStoreMounter

    mount_file_store_uploader AttachmentUploader

    self.table_name = 'vulnerability_archive_exports'

    belongs_to :project

    def retrieve_upload(_identifier, paths)
      Upload.find_by(model: self, path: paths)
    end

    def uploads_sharding_key
      { project_id: project_id }
    end
  end
end
