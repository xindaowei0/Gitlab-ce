# frozen_string_literal: true

module Sidebars
  module Projects
    module Menus
      class DuoResourcesMenu < ::Sidebars::Menu
        override :configure_menu_items
        def configure_menu_items
          add_item(duo_resources_menu_item)
          true
        end

        override :title
        def title
          _('Duo Catalog Resources')
        end

        override :sprite_icon
        def sprite_icon
          'package'
        end

        override :render?
        def render?
          # can?(context.current_user, :read_duo_catalog_resource, context.project)
          true
        end

        private

        def duo_resources_menu_item
          ::Sidebars::MenuItem.new(
            title: _('Duo Catalog Resources'),
            link: project_duo_catalog_resources_path(context.project),
            super_sidebar_parent: Sidebars::Projects::SuperSidebarMenus::CodeMenu,
            active_routes: { controller: 'projects/duo_catalog_resources' },
            item_id: :duo_resources
          )
        end
      end
    end
  end
end

Sidebars::Projects::Menus::PackagesRegistriesMenu.prepend_mod_with('Sidebars::Projects::Menus::DuoResourcesMenu')