# frozen_string_literal: true

class AddComplianceViolationUserMentionsProjectIdTrigger < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def up
    install_sharding_key_assignment_trigger(
      table: :compliance_violation_user_mentions,
      sharding_key: :project_id,
      parent_table: :project_compliance_violations,
      parent_sharding_key: :project_id,
      foreign_key: :project_compliance_violation_id
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: :compliance_violation_user_mentions,
      sharding_key: :project_id,
      parent_table: :project_compliance_violations,
      parent_sharding_key: :project_id,
      foreign_key: :project_compliance_violation_id
    )
  end
end
