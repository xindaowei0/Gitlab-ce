# frozen_string_literal: true

module CascadingSettingsHelper
  def cascading_settings_tooltip_data(attribute, object, settings_path_helper)
    settings = object.is_a?(Group) ? object.namespace_settings : object.project_setting
    locked_by_ancestor = settings.public_send(:"#{attribute}_locked_by_ancestor?") # rubocop:disable GitlabSecurity/PublicSend -- no user input

    tooltip_data = {
      locked_by_application_setting: settings.public_send(:"#{attribute}_locked_by_application_setting?"), # rubocop:disable GitlabSecurity/PublicSend -- no user input
      locked_by_ancestor: locked_by_ancestor
    }

    if locked_by_ancestor
      ancestor_namespace = settings.public_send(:"#{attribute}_locked_ancestor").namespace # rubocop:disable GitlabSecurity/PublicSend -- no user input

      tooltip_data[:ancestor_namespace] = {
        full_name: ancestor_namespace.full_name,
        path: settings_path_helper.call(ancestor_namespace)
      }
    end

    {
      tooltip_data: tooltip_data.to_json,
      testid: 'cascading-settings-lock-icon'
    }
  end

  def cascading_setting_locked?(attribute, object, **args)
    return false if object.nil?

    method_name = "#{attribute}_locked?"
    settings = object.is_a?(Group) ? object.namespace_settings : object.project_setting
    return false unless settings.respond_to?(method_name)

    settings.public_send(method_name, **args) # rubocop:disable GitlabSecurity/PublicSend -- no user input
  end
end
