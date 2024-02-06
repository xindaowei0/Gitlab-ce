# frozen_string_literal: true

module ActiveRecord
  class Base
    module SkipTransactionCheckAfterCommit
      def committed!(*args, **kwargs)
        Gitlab::ExclusiveLease.allowing_attempt_in_transaction do
          Sidekiq::Worker.skipping_transaction_check { super }
        end
      end
    end

    prepend SkipTransactionCheckAfterCommit
  end
end
