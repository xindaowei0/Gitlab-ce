# frozen_string_literal: true

module Gitlab
  module Database
    module QueryAnalyzers
      # Methods that are commonly used between analyzers
      class QueryAnalyzerHelpers
        class << self
          # There are two special cases where a DDL statement can include DML statements.
          # For this case, +select_tables+ should be empty, to avoid false positives.
          #
          # @example 1
          #          Creating a regular view
          #
          #          CREATE VIEW issues AS SELECT * FROM tickets
          # @example 2
          #          Creating a materialized view without any data
          #
          #          CREATE MATERIALIZED VIEW issues AS SELECT * FROM tickets WITH NO DATA
          def skip_dml_check?(parsed)
            dml_from_create_view?(parsed) || dml_from_empty_materialized_view?(parsed)
          end

          def dml_from_create_view?(parsed)
            parsed.pg.tree.stmts.select { |stmts| stmts.stmt.node == :view_stmt }.any?
          end

          def dml_from_empty_materialized_view?(parsed)
            parsed.pg.tree.stmts.any? do |stmts|
              create_table_statement = stmts.stmt.try(:create_table_as_stmt)

              next unless create_table_statement

              is_materialized_view = create_table_statement.objtype == :OBJECT_MATVIEW

              # Checks if materialized includes 'WITH NO DATA' statement
              is_materialized_view && create_table_statement.into.skip_data
            end
          end
        end
      end
    end
  end
end
