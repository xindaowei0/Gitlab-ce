# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- This is a shared module
# rubocop:disable Gitlab/ModuleWithInstanceVariables -- It's necessary here
module GemExtensions
  module ActiveRecord
    module ConnectionAdapters
      module Transaction
        module TransactionCallbacks
          def initialize(...)
            super

            @transaction_callbacks = []
          end

          def after_commit(&block)
            raise ArgumentError, '`after_commit` requires a block' unless block

            @transaction_callbacks << block
          end

          def commit_records
            super

            @transaction_callbacks.each(&:call)
          end
        end
      end
    end
  end
end
# rubocop:enable Gitlab/ModuleWithInstanceVariables
# rubocop:enable Gitlab/BoundedContexts
