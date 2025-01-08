# frozen_string_literal: true

module ActiveContext
  class Cache
    def self.with_cache(&blk)
      Gitlab::Redis::SharedState.with(&blk)
    end
  end
end
