# frozen_string_literal: true

module DesignManagement
  class GroupRepository < ApplicationRecord
    extend ::Gitlab::Utils::Override
    include ::Gitlab::Utils::StrongMemoize
    include HasRepository

    belongs_to :group, inverse_of: :design_management_group_repository
    # validates :group, :disk_path, presence: true, uniqueness: true
    validates :group, presence: true, uniqueness: true

    delegate :lfs_enabled?, :repository_storage, :run_after_commit, to: :group

    after_initialize :set_disk_path

    def repository
      DesignManagement::GitRepository.new(
        full_path,
        self,
        shard: repository_storage,
        disk_path: disk_path,
        repo_type: repo_type
      )
    end
    strong_memoize_attr :repository

    def full_path
      group.full_path + repo_type.path_suffix
    end

    # def disk_path
    #   storage.disk_path + repo_type.path_suffix
    # end

    private

    def repo_type
      Gitlab::GlRepository::DESIGN
    end

    override :storage
    def storage
      @storage ||= Storage::Hashed.new(group, prefix: Storage::Hashed::GROUP_REPOSITORY_PATH_PREFIX)
    end

    def set_disk_path
      return unless disk_path.blank?

      self.disk_path = storage.disk_path + repo_type.path_suffix
    end
  end
end
