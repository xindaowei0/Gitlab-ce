# frozen_string_literal: true

class CreateNamespaceTraversalPathsDict < ClickHouse::Migration
  def up
    definition = <<~SQL
      CREATE DICTIONARY IF NOT EXISTS namespace_traversal_paths_dict
      (
          `id` UInt64,
          `traversal_path` String
      )
      PRIMARY KEY id
        SOURCE(
          CLICKHOUSE(
            QUERY '
              SELECT id, traversal_path FROM (
                SELECT id, traversal_path
                FROM (
                  SELECT
                    id,
                    argMax(traversal_path, version) AS traversal_path,
                    argMax(deleted, version) AS deleted
                    FROM namespace_traversal_paths
                  GROUP BY id
                )
                WHERE deleted = false
              )
            '
          )
        )
        LIFETIME(MIN 60 MAX 300)
        LAYOUT(CACHE(SIZE_IN_CELLS 3000000))
    SQL

    create_dictionary(definition, source_tables: ['namespace_traversal_paths'])

    test_dictionary_access
  end

  def down
    execute('DROP DICTIONARY namespace_traversal_paths_dict')
  end

  private

  def test_dictionary_access
    execute("SELECT dictGetOrDefault('namespace_traversal_paths_dict', 'traversal_path', 1, '0/')")
  rescue ClickHouse::Client::DatabaseError => ex
    # rubocop: disable Rails/Output -- communicating to the user
    if ex.message.include?('Not enough privileges')
      puts "============================================================================"
      puts "Missing dictGet permission for the configured user."
      puts "Please grant the permission and retry the migration."
      puts ""
      puts "Standalone ClickHouse or ClickHouse cloud:"
      puts "GRANT dictGet ON DATABASE_NAME.* TO ROLE_OR_USER;"
      puts ""
      puts "HA ClickHouse:"
      puts "GRANT dictGet ON DATABASE_NAME.* TO ROLE_OR_USER ON CLUSTER CLUSTER_NAME;"
      puts ""
      puts "See our 'Database dictionary read support' in our docs for more information:"
      puts "https://docs.gitlab.com/integration/clickhouse/"
      puts "============================================================================"
    end
    # rubocop: enable Rails/Output

    raise ex
  end
end
