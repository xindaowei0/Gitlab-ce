# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Hierarchy < Base
        def after_create_copy
          # copy or relink parent and child items
        end

        def cleanup
          # do it
        end
      end
    end
  end
end
