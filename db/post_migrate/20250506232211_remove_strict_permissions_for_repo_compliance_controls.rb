# frozen_string_literal: true

class RemoveStrictPermissionsForRepoComplianceControls < Gitlab::Database::Migration[2.3]
  milestone '18.0'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  ENUM_VALUE_FOR_STRICT_PERMISSIONS_CONTROL = 35

  def up
    compliance_controls =
      ComplianceManagement::ComplianceFramework::ComplianceRequirementsControl
        .where(name: "strict_permissions_for_repo")

    return unless compliance_controls.exists?

    control_statuses =
      ComplianceManagement::ComplianceFramework::ProjectControlComplianceStatus
        .where(compliance_requirements_control_id: compliance_controls.ids)

    control_statuses.includes(:requirement_status).find_each do |control_status|
      requirement_status = control_status.requirement_status
      next unless requirement_status.exists?

      field = "#{control_status.status}_count"
      requirement_status[field] = requirement_status[field] - 1
      requirement_status.save!
    end

    control_statuses.delete_all
    compliance_controls.delete_all
  end

  def down
    # IrreversibleMigration
  end
end
