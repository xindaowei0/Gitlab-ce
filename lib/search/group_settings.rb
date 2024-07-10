# frozen_string_literal: true

module Search
  class GroupSettings
    include Rails.application.routes.url_helpers

    attr_reader :group

    def initialize(group)
      @group = group
    end

    def all
      general_settings.concat(
        repository_settings,
        ci_cd_settings
      )
    end

    def general_settings
      [
        { text: _('Naming, visibility'), href: edit_group_path(group, anchor: 'js-general-settings') },
        { text: _('Permissions and group features'), href: edit_group_path(group, anchor: 'js-permissions-settings') },
        { text: _('Badges'), href: edit_group_path(group, anchor: 'js-badge-settings') },
        { text: _('Advanced'), href: edit_group_path(group, anchor: 'js-advanced-settings') }
      ]
    end

    def repository_settings
      [
        { text: _('Deploy tokens'), href: group_settings_repository_path(group, anchor: 'js-deploy-tokens') },
        { text: _('Default branch'), href: group_settings_repository_path(group, anchor: 'js-default-branch-name') }
      ]
    end

    def ci_cd_settings
      [
        { text: _('General pipelines'), href: group_settings_ci_cd_path(group, anchor: 'js-general-pipeline-settings') }
      ]
    end
  end
end

Search::GroupSettings.prepend_mod
