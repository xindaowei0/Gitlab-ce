# frozen_string_literal: true

module Gitlab
  module Redis
    class ActionCable < ::Gitlab::Redis::Wrapper
      class << self
        # We shouldn't need a fallback as this is to be used during migration only,
        # but we need something here to avoid errors when health checks attempt to contact
        # all Redis instances.
        def config_fallback
          SharedState
        end
      end
    end
  end
end
