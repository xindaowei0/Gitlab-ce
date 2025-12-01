# frozen_string_literal: true

module WorkItems
  module SavedViews
    class SavedView < ApplicationRecord
      belongs_to :namespace
      belongs_to :author, foreign_key: :created_by_id, optional: true, inverse_of: :user, class_name: 'User'
      has_many :user_saved_views, class_name: 'WorkItems::SavedViews::UserSavedView'
      has_many :subscribed_users, through: :user_saved_views, source: :user
    end
  end
end
