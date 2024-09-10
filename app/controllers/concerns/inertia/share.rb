# frozen_string_literal: true

module Inertia
  module Share
    extend ActiveSupport::Concern

    included do
      layout "inertia"

      inertia_share sidebarData: -> { sidebar_data }
    end

    def sidebar_data
      group = @parent_group || @group
      nav = "your_work"

      sidebar_panel = helpers.super_sidebar_nav_panel(nav: nav, user: current_user, group: group, project: @project,
        current_ref: @current_ref, ref_type: @ref_type, viewed_user: @user)
      helpers.super_sidebar_context(current_user, group: group, project: @project, panel: sidebar_panel,
        panel_type: nav)
    end
  end
end
