# frozen_string_literal: true

module WorkItems
  module SavedViews
    class UserSavedView < ApplicationRecord
      include RelativePositioning

      belongs_to :namespace
      belongs_to :user, inverse_of: :user_saved_views
      belongs_to :saved_view, class_name: 'WorkItems::SavedViews::SavedView', inverse_of: :user_saved_views

      before_create :set_initial_position

      validates :saved_view_id, uniqueness: { scope: :user_id }
      scope :in_namespace, ->(namespace) { where(namespace: namespace) }
      scope :for_user, ->(user) { where(user: user) }
      scope :for_saved_view, ->(saved_view) { where(saved_view: saved_view) }

      class << self
        # Overridden in EE
        def user_saved_view_limit(_namespace)
          5
        end

        def relative_positioning_query_base(user_saved_view)
          in_namespace(user_saved_view.namespace).for_user(user_saved_view.user)
        end

        def relative_positioning_parent_column
          :namespace_id
        end
      end

      private

      def set_initial_position
        move_to_end if relative_position.nil?
      end
    end
  end
end

WorkItems::SavedViews::UserSavedView.prepend_mod
