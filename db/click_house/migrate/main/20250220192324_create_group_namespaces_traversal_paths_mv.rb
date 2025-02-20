# frozen_string_literal: true

class CreateGroupNamespacesTraversalPathsMv < ClickHouse::Migration
  def up
    execute <<-SQL
      CREATE MATERIALIZED VIEW group_namespaces_traversal_paths_mv
      TO namespace_paths
      AS
      SELECT
          id,
          if(length(traversal_ids) = 0, '0/', arrayStringConcat(traversal_ids, '/') || '/') as path,
          _siphon_replicated_at AS version,
          _siphon_deleted AS deleted
      FROM siphon_namespaces;
    SQL
  end

  def down
    execute <<-SQL
      DROP VIEW IF EXISTS group_namespaces_traversal_paths_mv
    SQL
  end
end
