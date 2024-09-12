# frozen_string_literal: true

class BackfillWorkspacesAgentConfigVersionWithLatestAgentConfigVersion < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    result = execute(<<-SQL)
      SELECT
        COUNT(*) AS count,
        config_table.cluster_agent_id
      FROM
        workspaces_agent_config_versions
      LEFT JOIN
        workspaces_agent_configs AS config_table
        ON workspaces_agent_config_versions.item_id = config_table.id
      GROUP BY
        config_table.cluster_agent_id;
    SQL

    result.each do |row|
      # latest version is always the count on workspaces_agent_config_versions + 1
      execute(<<-SQL)
        UPDATE
          workspaces
        SET
          workspaces_agent_config_version = #{row['count'] + 1}
        WHERE
          cluster_agent_id = #{row['cluster_agent_id']}
          AND
          workspaces_agent_config_version IS NULL;
      SQL
    end

    # any un-updated column should have version of 1, as there is no agent_cofig_version in place
    execute(<<-SQL)
      UPDATE
        workspaces
      SET
        workspaces_agent_config_version = 1
      WHERE
        workspaces_agent_config_version IS NULL;
    SQL
  end

  def down
    # backfill workspaces_agent_config_version column is irreversible
  end
end
