# frozen_string_literal: true

module Gitlab
  module Database
    module LoadBalancing
      # Tracking of load balancing state per user session.
      #
      # A session starts at the beginning of a request and ends once the request
      # has been completed. Sessions can be used to keep track of what hosts
      # should be used for queries.
      class Session
        CACHE_KEY = :gitlab_load_balancer_session

        def self.current
          RequestStore[CACHE_KEY] ||= new
        end

        def self.clear_session
          RequestStore.delete(CACHE_KEY)
        end

        def self.without_sticky_writes(&block)
          current.ignore_writes(&block)
        end

        def initialize
          @fallback_to_replicas_for_ambiguous_queries = false

          # stores per db flags (e.g. main, ci)
          @use_primary_map = { default: false }
          @performed_write_map = { default: false }
          @ignore_writes_map = { default: false }
          @use_replicas_for_read_queries_map = { default: false }
          @fallback_to_replicas_for_ambiguous_queries_map = { default: false }
        end

        def use_primary?(db = nil)
          lookup_map(@use_primary_map, key(db))
        end

        alias_method :using_primary?, :use_primary?

        def use_primary!(db = nil)
          @use_primary_map[key(db)] = true
        end

        def use_primary(db = nil, &blk)
          lookup_key = key(db)
          used_primary = @use_primary_map[lookup_key]
          @use_primary_map[lookup_key] = true

          yield
        ensure
          @use_primary_map[lookup_key] = used_primary || performed_write?(db)
        end

        def ignore_writes(db = nil, &block)
          @ignore_writes_map[key(db)] = true

          yield
        ensure
          @ignore_writes_map[key(db)] = false
        end

        # Indicates that the read SQL statements from anywhere inside this
        # blocks should use a replica, regardless of the current primary
        # stickiness or whether a write query is already performed in the
        # current session. This interface is reserved mostly for performance
        # purpose. This is a good tool to push expensive queries, which can
        # tolerate the replica lags, to the replicas.
        #
        # Write and ambiguous queries inside this block are still handled by
        # the primary.
        def use_replicas_for_read_queries(db = nil, &blk)
          lookup_key = key(db)
          previous_flag = @use_replicas_for_read_queries_map[lookup_key]
          @use_replicas_for_read_queries_map[lookup_key] = true
          yield
        ensure
          @use_replicas_for_read_queries_map[lookup_key] = previous_flag
        end

        def use_replicas_for_read_queries?(db = nil)
          lookup_map(@use_replicas_for_read_queries_map, key(db)) == true
        end

        # Indicate that the ambiguous SQL statements from anywhere inside this
        # block should use a replica. The ambiguous statements include:
        # - Transactions.
        # - Custom queries (via exec_query, execute, etc.)
        # - In-flight connection configuration change (SET LOCAL statement_timeout = 5000)
        #
        # This is a weak enforcement. This helper incorporates well with
        # primary stickiness:
        # - If the queries are about to write
        # - The current session already performed writes
        # - It prefers to use primary, aka, use_primary or use_primary! were called
        def fallback_to_replicas_for_ambiguous_queries(db = nil, &blk)
          lookup_key = key(db)
          previous_flag = @fallback_to_replicas_for_ambiguous_queries_map[lookup_key]
          @fallback_to_replicas_for_ambiguous_queries_map[lookup_key] = true
          yield
        ensure
          @fallback_to_replicas_for_ambiguous_queries_map[lookup_key] = previous_flag
        end

        def fallback_to_replicas_for_ambiguous_queries?(db = nil)
          lookup_map(@fallback_to_replicas_for_ambiguous_queries_map, key(db)) == true &&
            !use_primary?(db) &&
            !performed_write?(db)
        end

        def write!(db = nil)
          @performed_write_map[key(db)] = true

          return if ignore_writes?(db)

          use_primary!(db)
        end

        def ignore_writes?(db = nil)
          lookup_map(@ignore_writes_map, key(db))
        end

        def performed_write?(db = nil)
          lookup_map(@performed_write_map, key(db))
        end

        def lookup_map(hash, key)
          return hash[:default] if hash[:default] == true
          return hash.fetch(key) if hash.key?(key)

          hash[:default]
        end

        def key(db)
          db || :default
        end
      end
    end
  end
end
