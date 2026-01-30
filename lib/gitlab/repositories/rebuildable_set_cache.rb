# frozen_string_literal: true

# Interface to the Redis-backed cache store for keys that use a Redis set
# This is a copy of Gitlab::RepositorySetCache that will be extended with
# rebuild queue functionality for incremental ref cache updates.
module Gitlab
  module Repositories
    class RebuildableSetCache < Gitlab::SetCache
      PENDING_EVENT_TTL = 1.hour
      REBUILD_FLAG_TTL = 10.minutes
      TRUST_TTL = 1.hour

      attr_reader :repository, :namespace, :expires_in

      def initialize(repository, extra_namespace: nil, expires_in: 2.weeks)
        @repository = repository
        @namespace = repository.full_path.to_s
        @namespace += ":#{repository.project.id}" if repository.project
        @namespace = "#{@namespace}:#{extra_namespace}" if extra_namespace
        @expires_in = expires_in
      end

      def cache_key(type)
        super("#{type}:#{namespace}")
      end

      def pending_key(type)
        cache_key("#{type}_pending")
      end

      def rebuild_flag_key(type)
        cache_key("#{type}_rebuild")
      end

      def trust_key(type)
        cache_key("#{type}_trusted")
      end

      def trusted?(key)
        with { |redis| redis.exists?(trust_key(key)) } # rubocop:disable CodeReuse/ActiveRecord -- Not ActiveRecord
      rescue ::Redis::BaseError
        false
      end

      def rebuilding?(key)
        with { |redis| redis.exists?(rebuild_flag_key(key)) } # rubocop:disable CodeReuse/ActiveRecord -- Not ActiveRecord
      end

      # Handle individual ref changes (add or remove)
      # This is the entry point for incremental cache updates.
      # @param key [String] Cache key (e.g., 'branch_names', 'tag_names')
      # @param ref [String] Full ref path (e.g., "refs/heads/main")
      # @param deleted [Boolean] Whether the ref was deleted
      def handle_ref_change(key, ref, deleted)
        ref_name = Gitlab::Git.ref_name(ref)

        if rebuilding?(key)
          dual_write(key, ref_name, deleted)
        else
          simple_update(key, ref_name, deleted)
        end
      end

      def write(key, value)
        full_key = cache_key(key)

        with do |redis|
          redis.multi do |multi|
            multi.unlink(full_key)

            # Splitting into groups of 1000 prevents us from creating a too-long
            # Redis command
            value.each_slice(1000) { |subset| multi.sadd(full_key, subset) }

            multi.expire(full_key, expires_in)
          end
        end

        value
      end

      def fetch(key)
        full_key = cache_key(key)

        smembers, exists = with do |redis|
          redis.multi do |multi|
            multi.smembers(full_key)
            multi.exists?(full_key) # rubocop:disable CodeReuse/ActiveRecord -- Not ActiveRecord
          end
        end

        return smembers if exists

        log_cache_operation(key)

        write(key, yield)
      end

      # Searches the cache set using SSCAN with the MATCH option. The MATCH
      # parameter is the pattern argument.
      # See https://redis.io/commands/scan#the-match-option for more information.
      # Returns an Enumerator that enumerates all SSCAN hits.
      def search(key, pattern)
        full_key = cache_key(key)

        with do |redis|
          exists = redis.exists?(full_key) # rubocop:disable CodeReuse/ActiveRecord -- Not ActiveRecord
          write(key, yield) unless exists

          redis.sscan_each(full_key, match: pattern)
        end
      end

      private

      # Update cache by adding or removing a single ref (no rebuild in progress)
      # @param key [String] Cache key
      # @param ref_name [String] Short ref name (e.g., "main")
      # @param deleted [Boolean] Whether to remove (true) or add (false)
      def simple_update(key, ref_name, deleted)
        full_key = cache_key(key)

        with do |redis|
          if redis.exists?(full_key) # rubocop:disable CodeReuse/ActiveRecord -- Not ActiveRecord
            deleted ? redis.srem(full_key, ref_name) : redis.sadd(full_key, ref_name)
          end
        end
      rescue ::Redis::BaseError => e
        log_error(:simple_update_failed, key, e)
        mark_untrusted(key)
        raise
      end

      # Update cache and enqueue event during rebuild
      # Ensures no events are lost during cache reconstruction
      # @param key [String] Cache key
      # @param ref_name [String] Short ref name (e.g., "main")
      # @param deleted [Boolean] Whether to remove (true) or add (false)
      def dual_write(key, ref_name, deleted)
        full_key = cache_key(key)
        pending = pending_key(key)
        event = encode_event(ref_name, deleted)

        with do |redis|
          redis.pipelined do |pipeline|
            # Update cache immediately if it exists
            if deleted
              pipeline.srem(full_key, ref_name)
            else
              pipeline.sadd(full_key, ref_name)
            end

            # Enqueue event for rebuild process to reconcile
            pipeline.lpush(pending, event)
            pipeline.expire(pending, PENDING_EVENT_TTL)
          end
        end
      rescue ::Redis::BaseError => e
        log_error(:dual_write_failed, key, e)
        mark_untrusted(key)
        raise
      end

      # Encode event for pending queue
      # @param ref_name [String] Short ref name
      # @param deleted [Boolean] Whether ref was deleted
      # @return [String] Encoded event (e.g., "+main" or "-feature")
      def encode_event(ref_name, deleted)
        "#{deleted ? '-' : '+'}#{ref_name}"
      end

      # Decode event from pending queue
      # @param event [String] Encoded event (e.g., "+main" or "-feature")
      # @return [Array<String, Boolean>] [ref_name, deleted]
      def decode_event(event)
        return [nil, false] if event.blank?

        deleted = event.start_with?('-')
        ref_name = event[1..]

        [ref_name, deleted]
      end

      def mark_trusted(key)
        with { |redis| redis.set(trust_key(key), '1', ex: TRUST_TTL) }
      end

      def mark_untrusted(key)
        with { |redis| redis.del(trust_key(key)) }
      end

      def mark_rebuild_in_progress(key)
        with { |redis| redis.set(rebuild_flag_key(key), '1', ex: REBUILD_FLAG_TTL, nx: true) }
      end

      def mark_rebuild_complete(key)
        with { |redis| redis.del(rebuild_flag_key(key)) }
      end

      def log_cache_operation(key)
        Gitlab::AppLogger.info(
          message: 'RebuildableSetCache cache miss',
          cache_key: key,
          class: self.class.name
        )
      end

      def log_error(event, key, error)
        Gitlab::AppLogger.error(
          message: 'RebuildableSetCache error',
          event: event,
          cache_key: key,
          error_class: error.class.name,
          error_message: error.message,
          class: self.class.name
        )
      end

      def cache
        Gitlab::Redis::RepositoryCache
      end

      def with(&blk)
        cache.with(&blk) # rubocop:disable CodeReuse/ActiveRecord -- Not ActiveRecord
      end
    end
  end
end
