# frozen_string_literal: true

module Suggestions
  class OutdateService
    def execute(merge_request)
      # rubocop: disable CodeReuse/ActiveRecord
      suggestions = merge_request.suggestions.active.includes(:note)

      suggestions.find_in_batches(batch_size: 100) do |group|
        outdatable_suggestion_ids = []

        group.each do |suggestion|
          if suggestion.outdatable?
            outdatable_suggestion_ids << suggestion.id
          end
        end

        Suggestion.where(id: outdatable_suggestion_ids).update_all(outdated: true)
      end
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
