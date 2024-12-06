# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Development < ::WorkItems::DataSync::BaseCallback
        def after_save_commit
          # copy development data
        end

        def post_move_cleanup
          # do it
        end
      end
    end
  end
end
