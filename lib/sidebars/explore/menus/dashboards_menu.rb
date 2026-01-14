# frozen_string_literal: true

module Sidebars
  module Explore
    module Menus
      class DashboardsMenu < ::Sidebars::Menu
        override :link
        def link
          explore_dashboards_index_path
        end

        override :title
        def title
          _('Dashboards')
        end

        override :sprite_icon
        def sprite_icon
          'chart'
        end

        override :render?
        def render?
          true
        end

        override :active_routes
        def active_routes
          { controller: ['explore/dashboards'] }
        end
      end
    end
  end
end
