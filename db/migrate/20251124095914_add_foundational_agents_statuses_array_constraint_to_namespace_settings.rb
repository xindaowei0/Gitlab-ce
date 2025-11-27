# frozen_string_literal: true

class AddFoundationalAgentsStatusesArrayConstraintToNamespaceSettings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.7'

  CONSTRAINT_NAME = 'check_ai_namespace_settings_fas_statuses_is_array'

  def up
    add_check_constraint(
      :namespace_ai_settings,
      "(jsonb_typeof(foundational_agents_statuses) = 'array')",
      CONSTRAINT_NAME
    )
  end

  def down
    remove_check_constraint :namespace_ai_settings, CONSTRAINT_NAME
  end
end
