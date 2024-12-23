# frozen_string_literal: true

module RuboCop
  module Cop
    module Style
      # Checks that private methods in helpers start with an underscore.
      #
      #   # bad
      #   private
      #
      #   def method
      #
      #   # good
      #   private
      #
      #   def _method
      #
      class PrivateHelperMethods < RuboCop::Cop::Base
        include VisibilityHelp
        MSG = 'Private helper methods should begin with an underscore'

        def on_def(node)
          return if node.method_name.starts_with? '_'

          return unless node_visibility(node) == :private

          add_offense(node)
        end
      end
    end
  end
end
