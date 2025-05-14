# frozen_string_literal: true

class RemoveProjectFingerpintFromSecurityFindings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    remove_check_constraint :security_findings, 'check_b9508c6df8'
    remove_column :security_findings, :project_fingerprint
  end

  def down
    add_column :security_findings, :project_fingerprint, :string, limit: 40
    add_check_constraint :security_findings, 'char_length(project_fingerprint) <= 40', name: 'check_b9508c6df8'
    add_concurrent_index(:security_findings, :project_fingerprint, name: :security_findings_project_fingerprint_idx)
  end
end
