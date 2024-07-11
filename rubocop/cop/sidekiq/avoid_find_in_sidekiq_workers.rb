# frozen_string_literal: true

require_relative '../../code_reuse_helpers'

module RuboCop
  module Cop
    module Sidekiq
      # Checks for use of ActiveRecord find in Sidekiq workers.
      # @example
      #   # bad
      #   class ExampleWorker
      #     def perform
      #       record = Klass.find(id)
      #     end
      #   end
      #
      #   # good
      #   class ExampleWorker
      #     def perform
      #       record = Klass.find_by_id(id)
      #       return unless record
      #     end
      #   end
      #
      class AvoidFindInSidekiqWorkers < RuboCop::Cop::Base
        include CodeReuseHelpers

        DOC_LINK = 'https://docs.gitlab.com/ee/development/sidekiq/#retries'

        MSG = <<~MSG.freeze
          Refrain from using `find`, use `find_by` instead.
          A job should not fail when the record it was scheduled for is deleted.
          See #{DOC_LINK}.
        MSG

        def_node_matcher :find_method?, <<~PATTERN
          (send _ :find ...)
        PATTERN

        def on_send(node)
          return unless in_worker?(node)

          return unless find_method?(node)

          add_offense(node, message: MSG)
        end
      end
    end
  end
end
