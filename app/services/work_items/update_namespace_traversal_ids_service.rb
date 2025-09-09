# frozen_string_literal: true

module WorkItems
  class UpdateNamespaceTraversalIdsService
    include Gitlab::ExclusiveLeaseHelpers

    BATCH_SIZE = 100
    LEASE_TTL = 5.minutes
    LEASE_TRY_AFTER = 3.seconds

    def self.execute(namespace)
      new(namespace).execute
    end

    def initialize(namespace)
      @namespace = namespace
    end

    def execute
      in_lock(lease_key, ttl: LEASE_TTL, sleep_sec: LEASE_TRY_AFTER) { update_work_items }
    end

    private

    attr_reader :namespace

    def update_work_items
      namespace.work_items.each_batch(column: :iid, of: BATCH_SIZE) do |batch|
        batch.update_all(
          ["namespace_traversal_ids = (SELECT traversal_ids FROM namespaces WHERE id = ?)", namespace.id]
        )
      end
    end

    def lease_key
      "work_items:#{namespace.id}:update_namespace_traversal_ids"
    end
  end
end
