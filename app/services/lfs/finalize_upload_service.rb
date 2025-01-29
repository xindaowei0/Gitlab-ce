# frozen_string_literal: true

module Lfs
  class FinalizeUploadService
    InvalidUploadedFile = Class.new(StandardError)

    def initialize(oid:, size:, uploaded_file:, project:, repository_type:)
      @oid = oid
      @size = size
      @uploaded_file = uploaded_file
      @project = project
      @repository_type = repository_type
    end

    def execute
      validate_uploaded_file!

      if store_file!
        ServiceResponse.success
      else
        ServiceResponse.error(reason: :unprocessable_entity, message: 'Unprocessable entity')
      end
    rescue ActiveRecord::RecordInvalid
      ServiceResponse.error(reason: :invalid_record, message: 'Invalid record')
    rescue UploadedFile::InvalidPathError
      ServiceResponse.error(reason: :invalid_path, message: 'Invalid path')
    rescue ObjectStorage::RemoteStoreError
      ServiceResponse.error(reason: :remote_store_error, message: 'Remote store error')
    rescue InvalidUploadedFile
      ServiceResponse.error(reason: :invalid_uploaded_file, message: 'SHA256 or size mismatch')
    end

    private

    attr_reader :oid, :size, :uploaded_file, :project, :repository_type

    def store_file!
      object = LfsObject.for_oid_and_size(oid, size)

      if object
        replace_file!(object) unless object.file&.exists?
      else
        object = create_file!
      end

      return unless object

      LfsObjectsProject.link_to_project!(object, project, repository_type)
    end

    def create_file!
      return unless uploaded_file.is_a?(UploadedFile)

      LfsObject.create!(oid: oid, size: size, file: uploaded_file)
    end

    def replace_file!(lfs_object)
      raise UploadedFile::InvalidPathError unless uploaded_file.is_a?(UploadedFile)

      Gitlab::AppJsonLogger.info(message: "LFS file replaced because it did not exist", oid: oid, size: size)
      lfs_object.file = uploaded_file
      lfs_object.save!
    end

    def validate_uploaded_file!
      return unless uploaded_file

      return unless size != uploaded_file.size || oid != uploaded_file.sha256

      raise InvalidUploadedFile
    end
  end
end
