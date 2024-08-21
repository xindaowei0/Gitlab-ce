# frozen_string_literal: true

class AddCiJobVariablesProjectIdTrigger < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  TABLE_NAME = :ci_job_variables
  SHARDING_KEY = :project_id
  PARENT_TABLE = :p_ci_builds

  def up
    install_sharding_key_assignment_trigger(
      table: TABLE_NAME,
      sharding_key: SHARDING_KEY,
      parent_table: PARENT_TABLE,
      parent_sharding_key: SHARDING_KEY,
      foreign_key: :job_id
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: TABLE_NAME,
      sharding_key: SHARDING_KEY,
      parent_table: PARENT_TABLE,
      parent_sharding_key: SHARDING_KEY,
      foreign_key: :job_id
    )
  end
end
