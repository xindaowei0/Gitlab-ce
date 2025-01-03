# frozen_string_literal: true

class UserMention < ApplicationRecord
  self.abstract_class = true

  include UserMentionBehaviour

  scope :for_notes, ->(notes) { where(note_id: notes) }
end
