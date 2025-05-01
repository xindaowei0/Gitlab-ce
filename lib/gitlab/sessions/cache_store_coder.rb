# frozen_string_literal: true

module Gitlab
  module Sessions
    module CacheStoreCoder
      extend self

      include ActiveSupport::Cache::SerializerWithFallback

      MARSHAL_SIGNATURE = "\x04\x08".b.freeze

      def dump(entry)
        Marshal.dump(entry)
      end

      def dump_compressed(entry, threshold)
        Marshal.dump(entry.compressed(threshold))
      end

      alias_method :_load, :marshal_load
      public :_load

      def dumped?(dumped)
        dumped.start_with?(MARSHAL_SIGNATURE)
      end

      def load(payload)
        unmarshalled = super

        return unmarshalled if unmarshalled.is_a?(ActiveSupport::Cache::Entry)

        # The session payload coming from the old `RedisStore` is a hash,
        # whereas payload from `CacheStore` expects the hash to be wrapped in `ActiveSupport::Cache::Entry`.
        # The payload here is re-wrapped to make old sessions compatible when read by `CacheStore`.
        # https://gitlab.com/gitlab-com/gl-infra/data-access/durability/team/-/issues/35#note_2278902354
        ActiveSupport::Cache::Entry.new(unmarshalled)
      end
    end
  end
end
