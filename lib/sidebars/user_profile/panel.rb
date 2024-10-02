# frozen_string_literal: true

module Sidebars
  module UserProfile
    class Panel < ::Sidebars::Panel
      include UsersHelper
      include Gitlab::Allowable

      delegate :current_user, to: :@context

      override :configure_menus
      def configure_menus
        add_menus
      end

      override :aria_label
      def aria_label
        s_('UserProfile|User profile navigation')
      end

      override :super_sidebar_context_header
      def super_sidebar_context_header
        _('Profile')
      end

      override :render?
      def render?
        client_rendered_menu? || super
      end

      private

      def client_rendered_menu?
        # Menus are added in `app/assets/javascripts/profile/components/app.vue`
        # when `profile_tabs_vue` feature flag is enabled.
        Feature.enabled?(:profile_tabs_vue, context.current_user)
      end

      def add_menus
        return if client_rendered_menu?

        add_menu(Sidebars::UserProfile::Menus::ActivityMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::GroupsMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::ContributedProjectsMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::PersonalProjectsMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::StarredProjectsMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::SnippetsMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::FollowersMenu.new(context))
        add_menu(Sidebars::UserProfile::Menus::FollowingMenu.new(context))
      end
    end
  end
end
