# frozen_string_literal: true

module Gitlab
  module Redis
    class MultiStoreConnectionPool < ::ConnectionPool
      # We intercept the returned connection and borrow the connections
      # before yielding the block.
      def with
        super do |multistore|
          next yield multistore unless multistore.is_a?(Gitlab::Redis::MultiStore)

          multistore.with_borrowed_connection do
            yield multistore
          end
        end
      end
    end
  end
end
