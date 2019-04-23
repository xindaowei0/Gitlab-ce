# frozen_string_literal: true

module Projects
  class GitDeduplicationService < BaseService
    LEASE_TIMEOUT = 86400

    attr_reader :project

    class LeaseTaken < StandardError
      def to_s
        "Somebody already triggered git deduplication job for this project in the past #{LEASE_TIMEOUT / 60} minutes"
      end
    end

    def initialize(project)
      @project = project
    end

    def execute
      lease_uuid = try_obtain_lease
      raise LeaseTaken unless lease_uuid.present?

      return disconnect_git_alternates unless project.has_pool_repository?

      fetch_from_source if is_source_project

      project.link_pool_repository
    end

    private

    def disconnect_git_alternates
      project.repository.disconnect_alternates
    end

    def fetch_from_source
      project.pool_repository.object_pool.fetch
    end

    def is_source_project
      project.pool_repository.source_project.id == project.id
    end

    def try_obtain_lease
      lease = ::Gitlab::ExclusiveLease.new(lease_key, timeout: LEASE_TIMEOUT)
      lease.try_obtain
    end

    def lease_key
      "git_deduplication:#{@project.id}"
    end

    def object_pool_service
      @object_pool_service ||= Gitlab::GitalyClient::ObjectPoolService.new(self)
    end
  end
end