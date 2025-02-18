# frozen_string_literal: true

class ValidateTargetProjectIdComplianceViolations < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def up
    validate_foreign_key(:merge_requests_compliance_violations, :target_project_id)
  end

  def down
    # no-op
  end
end
