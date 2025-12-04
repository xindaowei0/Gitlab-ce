# frozen_string_literal: true

module Groups
  class SavedViewsController < Groups::ApplicationController
    before_action :authenticate_user!

    feature_category :team_planning

    def subscribe
      return not_found unless group.work_items_saved_views_enabled?(current_user)

      raise NotImplementedError
    end
  end
end
