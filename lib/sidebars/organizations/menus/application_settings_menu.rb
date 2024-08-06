# frozen_string_literal: true

module Sidebars
  module Organizations
    module Menus
      class ApplicationSettingsMenu < ::Sidebars::Menu
        override :title
        def title
          _('Application settings')
        end

        override :sprite_icon
        def sprite_icon
          'settings'
        end

        override :pick_into_super_sidebar?
        def pick_into_super_sidebar?
          true
        end

        override :render?
        def render?
          can?(context.current_user, :admin_organization, context.container)
        end

        override :configure_menu_items
        def configure_menu_items
          add_item(general_settings_menu_item)
        end

        private

        def general_settings_menu_item
          ::Sidebars::MenuItem.new(
            title: _('General'),
            link: general_application_settings_organization_path(context.container),
            active_routes: { path: 'organizations/application_settings#general' },
            item_id: :general_settings,
            container_html_options: { 'data-testid': 'admin-settings-general-link' }
          )
        end
      end
    end
  end
end
