# frozen_string_literal: true

class AddForeignKeyToComplianceControlsRequirementId < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :compliance_requirements_controls, :compliance_requirements, column: :compliance_requirement_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :compliance_requirements_controls, column: :compliance_requirement_id
    end
  end
end
