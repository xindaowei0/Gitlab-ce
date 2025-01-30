# frozen_string_literal: true

module Sidebars
  module YourWork
    module Menus
      class ImportHistoryMenu < ::Sidebars::Menu
        override :link
        def link
          history_import_bulk_imports_path
        end

        override :title
        def title
          _('Import History')
        end

        override :sprite_icon
        def sprite_icon
          'cloud-gear'
        end

        override :render?
        def render?
          !!context.current_user
        end

        override :active_routes
        def active_routes
          { controller: ['import/bulk_imports'] }
        end
      end
    end
  end
end
