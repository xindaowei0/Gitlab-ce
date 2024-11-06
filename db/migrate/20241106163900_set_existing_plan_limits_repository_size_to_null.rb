# frozen_string_literal: true

class SetExistingPlanLimitsRepositorySizeToNull < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  def up
    execute "UPDATE plan_limits SET repository_size = NULL"
  end
end
