# frozen_string_literal: true

class RemoveDefaultFromAbuseReportAssigneesOrganizationId < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  def change
    change_column_default(:abuse_report_assignees, :organization_id, from: 1, to: nil)
  end
end
