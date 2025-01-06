# frozen_string_literal: true

module WorkItems
  class UserPreference < ApplicationRecord
    self.table_name = 'work_item_user_preferences'

    belongs_to :user
    belongs_to :namespace
    belongs_to :work_item_type, class_name: 'WorkItems::Type'
  end
end
