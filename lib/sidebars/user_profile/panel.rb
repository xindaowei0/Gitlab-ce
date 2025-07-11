# frozen_string_literal: true

module Sidebars
  module UserProfile
    class Panel < ::Sidebars::Panel
      include ::UsersHelper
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
        # hide Profile header when user is logged in AND either:
        # 1. cannot access the profile (private/blocked), OR
        # 2. menus are empty (for any reason)
        return if context.current_user.present? && (logged_in_cannot_access_profile? || renderable_menus.empty?)

        _('Profile')
      end

      override :render?
      def render?
        return true if context.current_user.present?

        # signed-out users use default behavior
        super
      end

      override :renderable_menus
      def renderable_menus
        secure_menus = super

        # show empty sidebar for private/blocked profiles
        return [] if logged_in_cannot_access_profile?

        secure_menus
      end

      private

      def logged_in_cannot_access_profile?
        return false unless context.current_user.present?

        container = context.container
        current_user = context.current_user

        # Check if current user can read the profile
        !can?(current_user, :read_user_profile, container)
      end

      def add_legacy_menu?
        # When `profile_tabs_vue` feature flag is enabled, legacy profile pages
        # will be replaced by routes in `app/assets/javascripts/profile/components/app.vue`
        Feature.disabled?(:profile_tabs_vue, context.current_user)
      end

      def add_menus
        add_menu(Sidebars::UserProfile::Menus::OverviewMenu.new(context))

        return unless add_legacy_menu?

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
