# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      # This cop identifies direct calls to hard delete classes that could lead to data loss.
      class HardDeleteCalls < RuboCop::Cop::Base
        MSG = 'Avoid direct calls to hard delete classes to reduce risk of data loss.'

        HARD_DELETE_CLASSES = [
          'Projects::DestroyService',
          'ProjectDestroyWorker',
          'Groups::DestroyService',
          'GroupDestroyWorker'
        ].freeze

        def on_send(node)
          receiver = node.receiver

          return unless receiver && receiver.const_type?

          add_offense(node) if HARD_DELETE_CLASSES.include?(receiver.const_name)
        end
      end
    end
  end
end
