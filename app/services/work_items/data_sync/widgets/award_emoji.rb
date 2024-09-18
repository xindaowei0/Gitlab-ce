# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class AwardEmoji < Base
        def after_create_copy
          # copy emoji, e.g.
          # AwardEmojis::CopyService.new(work_item, target_work_item).execute
        end

        def cleanup
          # do it
        end
      end
    end
  end
end
