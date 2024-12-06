# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class CurrentUserTodos < ::WorkItems::DataSync::BaseCallback
        def after_save_commit
          # copy todos
        end

        def post_move_cleanup
          # do it
        end
      end
    end
  end
end
