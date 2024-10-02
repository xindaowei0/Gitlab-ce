# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class AwardEmoji < Base
        def after_save_commit
          return unless params[:operation] == :move
          return unless target_work_item.get_widget(:award_emoji)

          AwardEmojis::CopyService.new(work_item, target_work_item).execute
        end

        def post_move_cleanup
          work_item.award_emoji.delete_all
        end
      end
    end
  end
end
