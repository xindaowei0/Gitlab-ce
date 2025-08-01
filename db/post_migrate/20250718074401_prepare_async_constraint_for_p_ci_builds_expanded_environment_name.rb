# frozen_string_literal: true

class PrepareAsyncConstraintForPCiBuildsExpandedEnvironmentName < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def up
    prepare_partitioned_async_check_constraint_validation(:p_ci_builds, name: :check_627d41f639)
    prepare_partitioned_async_check_constraint_validation(:p_ci_builds, name: :check_66defbe4e1)
  end

  def down
    unprepare_partitioned_async_check_constraint_validation(:p_ci_builds, name: :check_627d41f639)
    unprepare_partitioned_async_check_constraint_validation(:p_ci_builds, name: :check_66defbe4e1)
  end
end
