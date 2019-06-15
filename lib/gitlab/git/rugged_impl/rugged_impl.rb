# frozen_string_literal: true
require 'json'

module Gitlab
  module Git
    module RuggedImpl
      module DetectNFS
        def self.can_use_rugged(repo)
          metadata_file = File.read(repo.path_to_gitaly_metadata_file)
          metadata_hash = JSON.parse(metadata_file)

          response = Gitlab::GitalyClient::ServerService.new(repo.storage).info

          storage_status = response.storage_statuses.find { |status| status.storage_name == repo.storage }

          filesystem_id, filesystem_type = storage_status.filesystem_id, storage_status.fs_type

          can_access_disk = filesystem_id == metadata_hash['gitaly_filesystem_id']

          can_access_disk && filesystem_type.include?('NFS') && Feature.enabled?(:rugged_find_commit)
        rescue StandardError
          false
        end
      end
    end
  end
end
