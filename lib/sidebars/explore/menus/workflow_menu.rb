# frozen_string_literal: true

module Sidebars # rubocop: disable Gitlab/BoundedContexts -- unknown
  module Explore
    module Menus
      class WorkflowMenu < ::Sidebars::Menu
        override :link
        def link
          explore_workflow_index_path
        end

        override :title
        def title
          _('Workflow')
        end

        override :sprite_icon
        def sprite_icon
          'tanuki-ai'
        end

        override :render?
        def render?
          Feature.enabled?(:global_workflow_catalog, current_user)
        end

        override :active_routes
        def active_routes
          { controller: ['explore/workflow'] }
        end
      end
    end
  end
end
