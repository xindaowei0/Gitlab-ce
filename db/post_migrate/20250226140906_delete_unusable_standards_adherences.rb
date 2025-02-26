# frozen_string_literal: true

class DeleteUnusableStandardsAdherences < Gitlab::Database::Migration[2.2]
  # Delete unusable project adherence records
  #
  # - Previous valid records were cleaned up in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/179944
  #   where we called RefreshWorker for all groups where the namespace was mismached
  #
  # - The underlying services have guard clauses that do not act on UserNamespaces or gropus that do not
  #   have the adherences feature enabled. Hence the reocords beloning to those groups were not updated.
  #   The adherence rows that belong to these groups and their projects are thus unusable and can be destroyed.
  #
  #   This data manipulation language is defined to destroy the remaining rows described above.
  milestone '17.10'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  def up
    return unless Gitlab.com?

    execute <<~SQL
      DELETE FROM project_compliance_standards_adherence
      WHERE id IN (
        SELECT
            project_compliance_standards_adherence.id
        FROM
            project_compliance_standards_adherence
        INNER JOIN projects ON projects.id = project_compliance_standards_adherence.project_id
        WHERE projects.namespace_id != project_compliance_standards_adherence.namespace_id
      );
    SQL
  end

  def down
    # no-op
  end
end
