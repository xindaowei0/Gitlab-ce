# frozen_string_literal: true

module Gitlab
  module Database
    module Sos
      class PgStatStatementsSettings < BaseDbStatsHandler
        include Gitlab::Utils::StrongMemoize

        QUERY = {
          pg_stat_statements: <<~SQL
            SELECT now() AS timestamp, *
            FROM pg_stat_statements
          SQL
        }.freeze

        def run
          return unless pg_stat_statements_installed?

          result = execute_query(QUERY.each_value.first)
          write_to_csv(QUERY.each_key.first, result, include_timestamp: true)
        end

        def pg_stat_statements_installed?
          query = "select exists(select 1 from pg_extension where extname = 'pg_stat_statements');"
          result = execute_query(query)
          result.first['exists']
        end
        strong_memoize_attr :pg_stat_statements_installed?
      end
    end
  end
end
