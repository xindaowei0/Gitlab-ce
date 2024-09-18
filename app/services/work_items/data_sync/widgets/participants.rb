# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Participants < Base
        def after_create_copy
          # copy user mentions
        end

        def cleanup
          # do it
        end
      end
    end
  end
end
