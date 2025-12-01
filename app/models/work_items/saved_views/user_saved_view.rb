# frozen_string_literal: true

module WorkItems
  module SavedViews
    class UserSavedView < ApplicationRecord
      belongs_to :namespace
      belongs_to :user
      belongs_to :saved_view
    end
  end
end
