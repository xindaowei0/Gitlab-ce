# frozen_string_literal: true

class BackfillDefaultPagesDeploymentLimit < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.9'

  def up
    plan = Plan.find_by(name: Plan::DEFAULT)

    return unless plan && plan.actual_limits
    return unless plan.actual_limits.active_versioned_pages_deployments_limit_by_namespace == 0

    plan.actual_limits.update!(active_versioned_pages_deployments_limit_by_namespace: PlanLimits::DEFAULT)
  end

  def down
    plan = Plan.find_by(name: Plan::DEFAULT)

    return unless plan && plan.actual_limits
    return if plan.actual_limits.active_versioned_pages_deployments_limit_by_namespace == 0

    plan.actual_limits.update!(active_versioned_pages_deployments_limit_by_namespace: 0)
  end
end
