# frozen_string_literal: true

class ChangeDefaultValueOfCiMaxArtifactSizeLsifOfPlanLimitsFrom100To200 < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def up
    with_lock_retries do
      change_column_default :plan_limits, :ci_max_artifact_size_lsif, 200
    end
  end

  def down
    with_lock_retries do
      change_column_default :plan_limits, :ci_max_artifact_size_lsif, 100
    end
  end
end
