# frozen_string_literal: true

class AddCiJobVariablesProjectIdTrigger < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  TABLE_NAME = :ci_job_variables
  SHARDING_KEY = :project_id
  PARENT_TABLE_NAME = :p_ci_builds
  PARENT_SHARDING_KEY = :id
  FOREIGN_KEY = :job_id

  def up
    install_sharding_key_assignment_trigger(
      table: TABLE_NAME,
      sharding_key: SHARDING_KEY,
      parent_table: PARENT_TABLE_NAME,
      parent_sharding_key: SHARDING_KEY,
      foreign_key: FOREIGN_KEY
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: TABLE_NAME,
      sharding_key: SHARDING_KEY,
      parent_table: PARENT_TABLE_NAME,
      parent_sharding_key: SHARDING_KEY,
      foreign_key: FOREIGN_KEY
    )
  end
end
