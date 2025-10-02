# frozen_string_literal: true

module Cells
  module TransactionCallback
    THREAD_VARIABLE_NAME = :cells_unique_transaction_callback_visited_stack

    def self.visited
      visited_stack.first # Flatten to the first
    end

    def self.last_visited
      visited_stack.last
    end

    def self.visited_stack
      Thread.current.thread_variable_get(THREAD_VARIABLE_NAME) ||
        Thread.current.thread_variable_set(THREAD_VARIABLE_NAME, [])
    end

    def begin_isolated_db_transaction(...)
      TransactionCallback.visited_stack << {}
      super
    end

    def begin_db_transaction
      TransactionCallback.visited_stack << {}
      super
    end

    def commit_db_transaction
      # Don't pop the visited stack yet, and only do that after it's
      # successfully committed, because errors can happen while claiming,
      # and when that happens, we'll roll it back, and we need to look at
      # the stack to know if it's a unbalanced ROLLBACK or not, therefore
      # we only pop after successful COMMIT or ROLLBACk.
      Unique.claim_and_commit(TransactionCallback.last_visited.values) do
        super
        TransactionCallback.visited_stack.pop
      end
    end

    def rollback_db_transaction
      Unique.rollback do
        super

        # Rails can be issuing unbalanced ROLLBACK (no corresponding BEGIN),
        # and in that case we ignore and do not need to rollback the last
        # lease because it's already committed! This can happen if there are
        # errors internally coming from Rails while committing to the local
        # database. We determine this by checking the visited stack. If the
        # stack is empty, it means it's not balanced and we do not want to
        # rollback on Topology service in this case.
        if TransactionCallback.visited_stack.empty?
          false
        else
          TransactionCallback.visited_stack.pop
          true
        end
      end
    end
  end
end
