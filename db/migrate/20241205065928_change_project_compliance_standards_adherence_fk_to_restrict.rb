class ChangeProjectComplianceStandardsAdherenceFkToRestrict < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def up
    remove_foreign_key :project_compliance_standards_adherence, column: :namespace_id

    # https://gitlab.com/gitlab-org/gitlab/-/issues/503968
    add_foreign_key :project_compliance_standards_adherence, :namespaces,
                    column: :namespace_id,
                    on_delete: :restrict
  end

  def down
    remove_foreign_key :project_compliance_standards_adherence, column: :namespace_id

    # Add back the original fk
    add_foreign_key :project_compliance_standards_adherence, :namespaces,
                    column: :namespace_id,
                    on_delete: :set_null
  end
end

