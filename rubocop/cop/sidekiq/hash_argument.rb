# frozen_string_literal: true

module RuboCop
  module Cop
    module Sidekiq
      # @example
      #
      #   # bad
      #   def perform(id)
      #     do_something(id, params)
      #   end
      #
      #   # good
      #   def perform(id, params = {})
      #     do_something(params)
      #   end
      #
      #   # good
      #   def perform(params = {})
      #     do_something(params)
      #   end
      #
      #   # good
      #   def perform(params)
      #     do_something(id, params)
      #   end
      #
      #   # good
      #   def perform(*args)
      #     do_something(args)
      #   end
      #
      #   # good
      #   def perform(**kwargs)
      #     do_something(kwargs)
      #   end
      #
      #   # good
      #   def perform(...)
      #     do_something(id, params)
      #   end
      #
      class HashArgument < RuboCop::Cop::Base
        MSG = 'Method must have at least one hash argument (params = {}). ' \
          'See https://docs.gitlab.com/development/sidekiq/compatibility_across_updates/#parameter-hash-argument'

        # @!method explicit_hash_arg?(node)
        def_node_matcher :explicit_hash_arg?, <<~PATTERN
          (optarg _ (hash))
        PATTERN

        # @!method param_arg?(node)
        def_node_matcher :param_arg?, <<~PATTERN
          (arg :params)
        PATTERN

        # @!method splat_arg?(node)
        def_node_matcher :splat_arg?, <<~PATTERN
          (restarg _)
        PATTERN

        # @!method kwsplat_arg?(node)
        def_node_matcher :kwsplat_arg?, <<~PATTERN
          (kwrestarg _)
        PATTERN

        # @!method forward_arg?(node)
        def_node_matcher :forward_arg?, <<~PATTERN
          (forward_arg)
        PATTERN

        def on_def(node)
          return unless node.method?(:perform)

          return if node.arguments.any? do |arg|
            explicit_hash_arg?(arg) || param_arg?(arg) || splat_arg?(arg) || kwsplat_arg?(arg) || forward_arg?(arg)
          end

          add_offense(node.loc.name)
        end
      end
    end
  end
end
