# frozen_string_literal: true

class AddSecretsLimitsToPlanLimits < Gitlab::Database::Migration[2.3]
  milestone '18.10'

  def change
    add_column :plan_limits, :project_secrets_manager_secrets, :integer, default: 100, null: false
    add_column :plan_limits, :group_secrets_manager_secrets, :integer, default: 500, null: false
  end
end
