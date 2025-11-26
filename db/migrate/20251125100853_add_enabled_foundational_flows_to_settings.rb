# frozen_string_literal: true

class AddEnabledFoundationalFlowsToSettings < Gitlab::Database::Migration[2.3]
  milestone '18.7'
  disable_ddl_transaction!

  def up
    add_column :namespace_settings, :enabled_foundational_flows, :jsonb, default: {}, null: true
    add_column :project_settings, :enabled_foundational_flows, :jsonb, default: {}, null: true

    add_check_constraint(
      :namespace_settings,
      "(jsonb_typeof(enabled_foundational_flows) = 'object')",
      'check_namespace_settings_enabled_foundational_flows_is_hash'
    )
    add_check_constraint(
      :project_settings,
      "(jsonb_typeof(enabled_foundational_flows) = 'object')",
      'check_project_settings_enabled_foundational_flows_is_hash'
    )
  end

  def down
    remove_column :namespace_settings, :enabled_foundational_flows
    remove_column :project_settings, :enabled_foundational_flows
  end
end
