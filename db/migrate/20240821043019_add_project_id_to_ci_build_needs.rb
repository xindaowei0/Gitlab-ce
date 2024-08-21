# frozen_string_literal: true

class AddProjectIdToCiBuildNeeds < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.4'

  def up
    add_column :ci_build_needs, :project_id, :bigint
    add_concurrent_index :ci_build_needs, :project_id
  end

  def down
    remove_column :ci_build_needs, :project_id
  end
end
