# frozen_string_literal: true

class AddNotNullConstraintToPCiBuilds < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.3'

  def up
    add_not_null_constraint :p_ci_builds, :project_id
  end

  def down
    remove_not_null_constraint :p_ci_builds, :project_id
  end
end
