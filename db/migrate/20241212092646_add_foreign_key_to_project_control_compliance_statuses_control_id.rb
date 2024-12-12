# frozen_string_literal: true

class AddForeignKeyToProjectControlComplianceStatusesControlId < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :project_control_compliance_statuses, :compliance_requirements_controls, column: :compliance_requirements_control_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :project_control_compliance_statuses, column: :compliance_requirements_control_id
    end
  end
end
