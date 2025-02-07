# frozen_string_literal: true

module Gitlab
  module Database
    module Sos
      class DbStatsQueries
        FINISHED = 3
        FINALIZED = 6

        class << self
          def pg_constraints
            <<~SQL
              SELECT
                c.relname AS table_name,
                con.conname AS constraint_name,
                pg_get_constraintdef(con.oid) AS constraint_definition
              FROM
                pg_constraint con
              JOIN
                pg_class c ON c.oid = con.conrelid
              WHERE
                con.convalidated = false
              ORDER BY
                c.relname, con.conname;
            SQL
          end

          def pg_role_db_setting
            'select * from pg_db_role_setting;'
          end

          def read_replica_count
            <<~SQL
              SELECT
                COUNT(*) as replica_count
              FROM
                pg_stat_replication
              WHERE
                state = 'streaming';
            SQL
          end

          def pg_show_all_settings
            'SHOW ALL;'
          end

          def bbm_status
            <<~SQL
              SELECT
                job_class_name,
                table_name,
                column_name,
                job_arguments
              FROM batched_background_migrations
              WHERE status NOT IN(#{FINISHED}, #{FINALIZED});
            SQL
          end

          def platform_info
            <<~SQL
            SELECT name AS key, setting AS value
            FROM pg_settings
            WHERE name IN (
              'server_version',
              'data_directory',
              'rds.extensions',
              'cloudsql.supported_extensions'
            )
            UNION ALL
            SELECT 'System information' AS key, version() AS value;
            SQL
          end
        end
      end
    end
  end
end
