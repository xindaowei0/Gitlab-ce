# frozen_string_literal: true

class AddCiBuildTraceChunksProjectIdTrigger < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def up
    install_sharding_key_assignment_trigger(
      table: :ci_build_trace_chunks,
      sharding_key: :project_id,
      parent_table: :p_ci_builds,
      parent_sharding_key: :project_id,
      foreign_key: :build_id
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: :ci_build_trace_chunks,
      sharding_key: :project_id,
      parent_table: :p_ci_builds,
      parent_sharding_key: :project_id,
      foreign_key: :build_id
    )
  end
end
