# frozen_string_literal: true

class AllowNullForPlanLimitsRepositorySize < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  def up
    change_column_null :plan_limits, :repository_size, true
    change_column_default :plan_limits, :repository_size, from: 0, to: nil
  end

  def down
    change_column_null :plan_limits, :repository_size, false
    change_column_default :plan_limits, :repository_size, from: nil, to: 0
  end
end
