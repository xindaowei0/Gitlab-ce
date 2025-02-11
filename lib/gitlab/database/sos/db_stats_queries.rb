# frozen_string_literal: true

module Gitlab
  module Database
    module Sos
      module DbStatsQueries
        class << self
          def table_relation_size
            <<~SQL.squish
            SELECT
              N.nspname || '.' || C.relname AS "relation",
                pg_size_pretty(pg_total_relation_size(C.oid)) AS "total_size"
              FROM
                pg_class C
              JOIN
                pg_namespace N ON N.oid = C.relnamespace
              WHERE
                N.nspname NOT IN ('pg_catalog', 'information_schema', 'pg_toast')
              ORDER BY
                pg_total_relation_size(C.oid) DESC;
            SQL
          end

          def pg_lock_stat_activity
            <<~SQL.squish
            SELECT
              a.pid,
              a.usename,
              a.application_name,
              a.client_addr,
              a.backend_start,
              a.query_start,
              a.state,
              a.wait_event_type,
              a.wait_event,
              a.query,
              l.locktype,
              l.mode,
              l.granted,
              l.relation::regclass AS locked_relation
            FROM
              pg_stat_activity a
            LEFT JOIN
              pg_locks l ON l.pid = a.pid
            WHERE
              a.state != 'idle'
            ORDER BY
              a.query_start DESC;
            SQL
          end

          def pg_stat_user_tables
            'select * from pg_stat_user_tables;'
          end

          def pg_stat_user_indexes
            'select * from pg_stat_user_indexes;'
          end

          def pg_statio_user_tables
            'select * from pg_statio_user_tables;'
          end

          def pg_statio_user_indexes
            'select * from pg_statio_user_indexes;'
          end
        end
      end
    end
  end
end
