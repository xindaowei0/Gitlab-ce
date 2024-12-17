# frozen_string_literal: true

class RenameProjectIdToIdInProjectSecuritySettings < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    rename_column :project_security_settings, :project_id, :id
  end
end
