# frozen_string_literal: true

class ConvertIdColumnsToBigint < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::SchemaHelpers

  milestone '17.2'

  disable_ddl_transaction!

  def up
    return unless Gitlab.dev_or_test_env?

    find_id_column_sql = <<~SQL.strip
      SELECT table_name, column_name, data_type, column_default FROM information_schema.columns a
      WHERE a.table_schema = 'public'
      AND (
          -- columns like "id" and "project_id"
        (a.data_type = 'integer' AND (a.column_name = 'id' OR a.column_name LIKE '%_id'))
        OR
        -- columns like "traversal_ids"
        (a.data_type = 'ARRAY' AND a.udt_name = '_int4' AND a.column_name LIKE '%_ids')
      )
      AND NOT EXISTS (
      -- skip columns when migration is in progress
      SELECT 1 FROM information_schema.columns b WHERE b.table_schema = a.table_schema AND b.table_name = a.table_name
      AND b.data_type = 'bigint' AND b.column_name = (a.column_name || '_convert_to_bigint')
      )
      AND NOT EXISTS (
      -- skip columns from partitioned tables
      SELECT 1 FROM postgres_partitions c WHERE c.schema = 'public' AND c.name = a.table_name
      )
      ORDER BY table_schema, table_name, column_name
    SQL

    suppress_messages do
      connection
        .select_rows(find_id_column_sql)
        .each do |table_name, column_name, data_type, column_default|
          convert_column(table_name, column_name, data_type, column_default)
        end

      update_next_traversal_ids_sibling_function
      convert_trigger_columns
      restore_index_names
    end
  end

  def down
    # no-op
  end

  private

  # For columns that are part of trigger definition, we need to drop the trigger
  # in order to change the type, and then restore the trigger.
  def convert_trigger_columns
    # namespaces
    execute('DROP TRIGGER trigger_namespaces_traversal_ids_on_update ON namespaces')
    execute(
      <<~SQL.strip
        ALTER TABLE namespaces
        ALTER COLUMN traversal_ids TYPE bigint[],
        ALTER COLUMN traversal_ids SET DEFAULT '{}'::bigint[]
      SQL
    )
    create_trigger(:namespaces, :trigger_namespaces_traversal_ids_on_update, :insert_namespaces_sync_event,
      fires: 'AFTER UPDATE') do
      'WHEN (old.traversal_ids IS DISTINCT FROM new.traversal_ids)'
    end
  end

  def update_next_traversal_ids_sibling_function
    execute(<<~SQL)
      CREATE OR REPLACE FUNCTION next_traversal_ids_sibling(traversal_ids bigint[]) RETURNS bigint[]
          LANGUAGE plpgsql IMMUTABLE STRICT
          AS $$
      BEGIN
        return traversal_ids[1:array_length(traversal_ids, 1)-1] ||
        ARRAY[traversal_ids[array_length(traversal_ids, 1)]+1];
      END;
      $$
    SQL

    execute(<<~SQL)
      DROP FUNCTION IF EXISTS next_traversal_ids_sibling(integer[])
    SQL
  end

  # When the type is changed, any indexes on the column are recreated for partitions,
  # and PostgreSQL is generating different names than what we already have,
  # so we have to rename these indexes to restore original names.
  def restore_index_names
    rename_index_if_exists(
      :ci_builds_metadata,
      :ci_builds_metadata_project_id_idx,
      :index_ci_builds_metadata_on_project_id
    )

    rename_index_if_exists(
      :ci_stages,
      :ci_stages_project_id_idx,
      :index_ci_stages_on_project_id
    )

    rename_index_if_exists(
      :ci_job_artifacts,
      :ci_job_artifacts_file_type_project_id_created_at_idx,
      :index_ci_job_artifacts_on_file_type_for_devops_adoption
    )

    rename_index_if_exists(
      :ci_job_artifacts,
      :ci_job_artifacts_project_id_created_at_id_idx,
      :index_ci_job_artifacts_on_id_project_id_and_created_at
    )

    rename_index_if_exists(
      :ci_job_artifacts,
      :ci_job_artifacts_project_id_file_type_id_idx,
      :index_ci_job_artifacts_on_id_project_id_and_file_type
    )

    rename_index_if_exists(
      :ci_job_artifacts,
      :ci_job_artifacts_project_id_id_idx,
      :index_ci_job_artifacts_for_terraform_reports
    )

    rename_index_if_exists(
      :ci_job_artifacts,
      :ci_job_artifacts_project_id_id_idx1,
      :index_ci_job_artifacts_on_project_id_and_id
    )

    rename_index_if_exists(
      :ci_job_artifacts,
      :ci_job_artifacts_project_id_idx,
      :index_ci_job_artifacts_on_project_id_for_security_reports
    )

    rename_index_if_exists(
      :ci_stages,
      :ci_stages_project_id_idx,
      :index_ci_stages_on_project_id
    )
  end

  def rename_index_if_exists(table_name, old_index_name, new_index_name)
    return unless index_name_exists?(table_name, old_index_name)

    rename_index(table_name, old_index_name, new_index_name)
  end

  def convert_column(table_name, column_name, data_type, column_default)
    if table_name == 'integrations' && column_name == 'project_id'
      convert_integrations_project_id
    elsif table_name == 'projects' && column_name == 'namespace_id'
      convert_projects_namespace_id
    else
      return if skip_column?(table_name, column_name)

      new_data_type = 'bigint'
      new_data_type += '[]' if data_type == 'ARRAY'

      set_default = (", ALTER COLUMN #{column_name} SET DEFAULT '{}'::bigint[]" if column_default == "'{}'::integer[]")

      execute("ALTER TABLE public.#{table_name} ALTER COLUMN #{column_name} TYPE #{new_data_type}#{set_default}")
    end
  end

  def convert_integrations_project_id
    execute("DROP TRIGGER trigger_has_external_issue_tracker_on_delete ON integrations")
    execute("DROP TRIGGER trigger_has_external_issue_tracker_on_insert ON integrations")
    execute("DROP TRIGGER trigger_has_external_issue_tracker_on_update ON integrations")
    execute("DROP TRIGGER trigger_has_external_wiki_on_delete ON integrations")
    execute("DROP TRIGGER trigger_has_external_wiki_on_insert ON integrations")
    execute("DROP TRIGGER trigger_has_external_wiki_on_type_new_updated ON integrations")
    execute("DROP TRIGGER trigger_has_external_wiki_on_update ON integrations")
    execute('ALTER TABLE integrations ALTER COLUMN project_id TYPE bigint')
    create_trigger(:integrations, :trigger_has_external_issue_tracker_on_delete, :set_has_external_issue_tracker,
      fires: 'AFTER DELETE') do
      "WHEN (old.category::text = 'issue_tracker'::text AND old.active = true AND old.project_id IS NOT NULL)"
    end
    create_trigger(:integrations, :trigger_has_external_issue_tracker_on_insert, :set_has_external_issue_tracker,
      fires: 'AFTER INSERT') do
      "WHEN (new.category::text = 'issue_tracker'::text AND new.active = true AND new.project_id IS NOT NULL)"
    end
    create_trigger(:integrations, :trigger_has_external_issue_tracker_on_update, :set_has_external_issue_tracker,
      fires: 'AFTER UPDATE') do
      "WHEN (new.category::text = 'issue_tracker'::text AND old.active <> new.active AND new.project_id IS NOT NULL)"
    end
    create_trigger(:integrations, :trigger_has_external_wiki_on_delete, :set_has_external_wiki,
      fires: 'AFTER DELETE') do
      "WHEN (old.type_new = 'Integrations::ExternalWiki'::text AND old.project_id IS NOT NULL)"
    end
    create_trigger(:integrations, :trigger_has_external_wiki_on_insert, :set_has_external_wiki,
      fires: 'AFTER INSERT') do
      "WHEN (new.active = true AND new.type_new = 'Integrations::ExternalWiki'::text AND new.project_id IS NOT NULL)"
    end
    create_trigger(:integrations, :trigger_has_external_wiki_on_type_new_updated, :set_has_external_wiki,
      fires: 'AFTER UPDATE OF type_new') do
      "WHEN (new.type_new = 'Integrations::ExternalWiki'::text AND new.project_id IS NOT NULL)"
    end
    create_trigger(:integrations, :trigger_has_external_wiki_on_update, :set_has_external_wiki,
      fires: 'AFTER UPDATE') do
      <<~SQL.strip
        WHEN (new.type_new = 'Integrations::ExternalWiki'::text AND old.active <> new.active
        AND new.project_id IS NOT NULL)
      SQL
    end
  end

  def convert_projects_namespace_id
    execute('DROP TRIGGER trigger_projects_parent_id_on_update ON projects')
    execute('ALTER TABLE projects ALTER COLUMN namespace_id TYPE bigint')
    create_trigger(:projects, :trigger_projects_parent_id_on_update, :insert_projects_sync_event,
      fires: 'AFTER UPDATE') do
      "WHEN (old.namespace_id IS DISTINCT FROM new.namespace_id)"
    end
  end

  def skip_column?(table_name, column_name)
    [
      %w[namespaces traversal_ids]
      # %w[namespaces id],
      # %w[ci_namespace_mirrors traversal_ids],
      # %w[ci_namespace_mirrors namespace_id]
    ].include?([table_name, column_name])
  end
end
