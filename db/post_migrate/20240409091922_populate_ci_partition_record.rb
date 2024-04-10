# frozen_string_literal: true

class PopulateCiPartitionRecord < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_ci
  milestone '16.11'

  def up
    return if !!connection.select_value("SELECT EXISTS (SELECT 1 FROM ci_partitions WHERE id = 100);")

    execute("INSERT INTO ci_partitions(id, created_at, updated_at) VALUES('100', NOW(), NOW());")
  end

  def down
    execute("DELETE FROM ci_partitions WHERE id = 100;")
  end
end
