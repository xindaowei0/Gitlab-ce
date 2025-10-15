# frozen_string_literal: true

module Gitlab
  module UserPreferences
    # Computes the merged, re-ordered list of frequently used emojis.
    # The resulting list keeps the newest (incoming) emojis first, followed by
    # any remaining existing ones, capped to MAX_ITEMS.
    class FrequentlyUsedEmojisMerger
      MAX_ITEMS = 27

      def self.merge(current:, incoming:)
        current_list = current.to_s.split(',').filter_map(&:presence)
        new_list = incoming.to_s.split(',').filter_map(&:presence)

        (new_list + (current_list - new_list)).first(MAX_ITEMS).join(',')
      end
    end
  end
end
