# frozen_string_literal: true

require_relative '../../code_reuse_helpers'

module RuboCop
  module Cop
    module Scalability
      # This cop checks for the presence of a `concurrency_limit` call
      # in Sidekiq worker classes unless the worker includes a permitted module.
      #
      # @example
      #
      # # bad
      # class NoLimitWorker
      #   include Sidekiq::Worker
      #
      #   def perform
      #   end
      # end
      #
      # # good
      # class LimitedWorker
      #   include Sidekiq::Worker
      #
      #   concurrency_limit -> { 10 }
      #
      #   def perform
      #   end
      # end
      #
      # # good with permitted concern that has `concurrency_limit`
      # class WorkerWithPermittedModule
      #   include Sidekiq::Worker
      #   include Search::Worker
      #
      #   def perform
      #   end
      # end
      #
      class ConcurrencyLimit < RuboCop::Cop::Base
        include CodeReuseHelpers

        MSG = 'Workers should set `concurrency_limit` to prevent incidents. Please refer to https://docs.gitlab.com/ee/development/sidekiq/#concurrency-limit'

        PERMITTED_MODULES = [
          'Search::Worker'
        ].freeze

        def_node_search :concurrency_limit?, <<~PATTERN
          (send nil? :concurrency_limit ...)
        PATTERN

        def on_class(node)
          return unless in_worker?(node)
          return if concurrency_limit?(node) || includes_permitted_module?(node)

          add_offense(node)
        end

        private

        def in_worker?(node)
          node.each_descendant(:send).any? do |descendant|
            descendant.method_name == :include && descendant.arguments.any? do |arg|
              arg.const_name == 'Sidekiq::Worker' || arg.const_name == 'ApplicationWorker'
            end
          end
        end

        def includes_permitted_module?(node)
          node.each_descendant(:send).any? do |descendant|
            descendant.method_name == :include && descendant.arguments.any? do |arg|
              PERMITTED_MODULES.include?(arg.const_name)
            end
          end
        end
      end
    end
  end
end
