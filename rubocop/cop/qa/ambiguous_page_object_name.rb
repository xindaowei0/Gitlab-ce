# frozen_string_literal: true

require_relative '../../qa_helpers'

module RuboCop
  module Cop
    module QA
      # This cop checks for the usage of the ambiguous name "page"
      #
      # @example
      #
      #   # bad
      #   Page::Object.perform do |page| do ...
      #   Page::Another.perform { |page| ... }
      #
      #   # good
      #   Page::Object.perform do |object| do ...
      #   Page::Another.perform { |another| ... }
      class AmbiguousPageObjectName < RuboCop::Cop::Cop
        include QAHelpers

        MESSAGE = "Don't use a 'page' as a name for a Page Object. Use `%s` instead.".freeze

        def_node_matcher :ambiguous_page_arg?, <<~PATTERN
          (block
            (send
              (const
                (const nil :Page) :Object) :perform)
            (args
              (arg :page))
            (send
              (lvar :page) :do_something))
        PATTERN

        def on_block(node)
          return unless in_qa_file?(node)
          return unless node.method_name == :perform

          node.each_child_node do |n|
            if n.args_type?

            end
          end
        end
      end
    end
  end
end
