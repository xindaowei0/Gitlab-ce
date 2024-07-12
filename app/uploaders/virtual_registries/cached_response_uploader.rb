# frozen_string_literal: true

module VirtualRegistries
  class CachedResponseUploader < GitlabUploader
    include ObjectStorage::Concern

    storage_location :packages

    alias_method :upload, :model

    before :cache, :set_content_type
    storage_location :dependency_proxy

    delegate :filename, to: :model

    def store_dir
      dynamic_segment
    end

    private

    def set_content_type(file)
      file.content_type = model.content_type
    end

    def dynamic_segment
      model.object_storage_key
    end
  end
end
