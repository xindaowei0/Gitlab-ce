# frozen_string_literal: true

class RemoveComplianceRequirementsRequirementTypeColumn < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    remove_column :compliance_requirements, :requirement_type, if_exists: true
  end

  def down
    add_column(:compliance_requirements, :requirement_type, :smallint, null: false, default: 0, if_not_exists: true)
  end
end
