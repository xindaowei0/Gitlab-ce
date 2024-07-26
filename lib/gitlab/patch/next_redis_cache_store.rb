# frozen_string_literal: true

module Gitlab
  module Patch
    module NextRedisCacheStore
      # We will try keep patched code explicit and matching the original signature in
      # https://github.com/rails/rails/blob/7.1.1/activesupport/lib/active_support/cache/redis_cache_store.rb#L320
      def read_multi_entries(names, **options) # rubocop:disable Style/ArgumentsForwarding -- TODO: Overriding existing method
        return super unless enable_rails_cache_pipeline_patch?
        return super unless use_patched_mget?

        patched_read_multi_mget(names, **options) # rubocop:disable Style/ArgumentsForwarding -- TODO: Overriding existing method
      end

      # `delete_multi_entries` in Rails runs a multi-key `del` command
      # patch will run pipelined single-key `del` for Redis Cluster compatibility
      def delete_multi_entries(entries, **options)
        return super unless enable_rails_cache_pipeline_patch?

        redis.with do |conn|
          ::Gitlab::Redis::ClusterUtil.batch_del(entries, conn)
        end
      end

      # `write_multi_entries` in Rails runs multi-key writes
      # patch will run pipelined single-key for Redis Cluster compatibility
      def write_multi_entries(entries, expires_in: nil, race_condition_ttl: nil, **options)
        return super unless enable_rails_cache_pipeline_patch?
        return if entries.empty?

        failsafe :write_multi_entries do
          entries.each_slice(pipeline_batch_size) do |subset|
            redis.with do |conn|
              conn.pipelined do |pipeline|
                subset.each do |key, entry|
                  write_entry(key, entry, **options.merge({ pipeline: pipeline }))
                end
              end
            end
          end
        end
      end

      # Copied from https://github.com/rails/rails/blob/v6.1.6.1/activesupport/lib/active_support/cache/redis_cache_store.rb
      # re-implements `read_multi_mget` using a pipeline of `get`s rather than an `mget`
      #
      def patched_read_multi_mget(names, **options)
        options = merged_options(options)
        return {} if names == []

        raw = options&.fetch(:raw, false)

        keys = names.map { |name| normalize_key(name, options) }

        values = failsafe(:patched_read_multi_mget, returning: {}) do
          redis.with do |c|
            ::Gitlab::Redis::ClusterUtil.batch_get(keys, c)
          end
        end

        names.zip(values).each_with_object({}) do |(name, value), results|
          if value # rubocop:disable Style/Next -- TODO: Overriding existing method
            entry = deserialize_entry(value, raw: raw)
            unless entry.nil? || entry.expired? || entry.mismatched?(normalize_version(name, options))
              results[name] = entry.value
            end
          end
        end
      end

      private

      def enable_rails_cache_pipeline_patch?
        redis.with { |c| ::Gitlab::Redis::ClusterUtil.cluster?(c) }
      end

      # MultiStore reads ONLY from the default store (no fallback), hence we can use `mget`
      # if the default store is not a Redis::Cluster. We should do that as pipelining gets on a single redis is slow
      def use_patched_mget?
        redis.with do |conn|
          next true unless conn.is_a?(Gitlab::Redis::MultiStore)

          ::Gitlab::Redis::ClusterUtil.cluster?(conn.default_store)
        end
      end

      def pipeline_batch_size
        @pipeline_batch_size ||= [ENV['GITLAB_REDIS_CLUSTER_PIPELINE_BATCH_LIMIT'].to_i, 1000].max
      end
    end
  end
end
