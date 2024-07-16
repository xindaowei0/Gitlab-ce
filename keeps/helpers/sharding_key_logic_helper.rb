# frozen_string_literal: true

module Keeps
  module Helpers
    class ShardingKeyLogicHelper
      def column_not_nullable?(table, column, require_valid_constraint: false)
        connection = ApplicationRecord.connection

        not_null_constraint_check = <<~SQL
          SELECT 1
          FROM pg_constraint
          INNER JOIN pg_class ON pg_constraint.conrelid = pg_class.oid
          WHERE pg_class.relname = '#{table}'
          AND contype = 'c'
          AND pg_get_constraintdef(pg_constraint.oid) ILIKE '%#{column} IS NOT NULL%'
        SQL

        not_null_constraint_check << "\nAND convalidated = 't'" if require_valid_constraint

        connection.execute(not_null_constraint_check).count > 0
      end
    end
  end
end
