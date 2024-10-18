# frozen_string_literal: true

class AddEnabledIntegrationsCascadingSetting < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  include Gitlab::Database::MigrationHelpers::CascadingNamespaceSettings

  def up
    # TODO because they're not enabled
    # TODO maybe "allow_all_integrations"
    # TODO maybe "allowed_integrations"
    add_cascading_namespace_setting :enable_all_integrations, :boolean, default: true, null: false
    # add_cascading_namespace_setting :enabled_integrations, :jsonb, default: [], null: false
    add_cascading_namespace_setting :enabled_integrations, :text, array: true, default: [], null: false
  end

  def down
    remove_cascading_namespace_setting :enabled_integrations
    remove_cascading_namespace_setting :enable_all_integrations
  end
end
