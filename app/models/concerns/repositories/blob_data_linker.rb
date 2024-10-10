# frozen_string_literal: true

module Repositories
  module BlobDataLinker
    extend ActiveSupport::Concern

    private

    def load_linked_data(source_blob)
      target_blob = fetch_target_blob(source_blob)
      return source_blob unless target_blob

      source_blob.symlink_content!(target_blob)
    end

    def fetch_target_blob(source_blob, loaded_paths = nil, follows_remaining = 2)
      loaded_paths ||= [source_blob.path]
      return unless source_blob&.symlink?

      linked_path = source_blob.linked_path
      return if linked_path.nil? || loaded_paths.include?(linked_path)

      target_blob = source_blob.repository.blob_at(source_blob.commit_id, linked_path)
      return target_blob unless target_blob&.symlink?
      # If we have reached the maximum depth we should render the original blob data
      return if follows_remaining == 0

      fetch_target_blob(target_blob, loaded_paths << linked_path, follows_remaining - 1)
    end
  end
end
