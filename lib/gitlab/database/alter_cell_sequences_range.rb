# frozen_string_literal: true

module Gitlab
  module Database
    class AlterCellSequencesRange
      attr_reader :minval, :maxval, :logger

      def initialize(minval, maxval, logger: Gitlab::AppLogger)
        raise 'Either minval or maxval is required to alter sequence range' unless minval.present? || maxval.present?

        @minval = minval
        @maxval = maxval
        @logger = logger
      end

      def execute
        cell_sequences.each do |cell_sequence|
          ApplicationRecord.connection.execute(alter_sequence_query(cell_sequence))
        rescue ActiveRecord::StatementInvalid => error
          raise unless error.cause.is_a?(PG::InvalidParameterValue)

          logger.info(error)
        end
      end

      private

      def cell_tables
        Gitlab::Database::Dictionary.entries.find_all_cell_entries.map(&:table_name)
      end

      def cell_sequences
        tables_list = cell_tables.map { |t| "'#{t}'" }.join(',')

        sequences_sql = <<-SQL
          SELECT seq.relname AS sequence_name
          FROM pg_class seq
          WHERE seq.relkind = 'S'
          AND seq.oid IN (
              SELECT dep.objid FROM pg_depend dep
              JOIN pg_class AS tbl ON dep.refobjid = tbl.oid
              WHERE tbl.relname IN (#{tables_list})
              AND dep.refclassid = 'pg_class'::regclass
          );
        SQL

        ApplicationRecord.connection.select_rows(sequences_sql).flatten.uniq
      end

      def alter_sequence_query(sequence_name)
        sql = "ALTER SEQUENCE #{sequence_name}"
        sql += " START #{minval} RESTART #{minval} MINVALUE #{minval}" if minval.present?
        return sql unless maxval.present?

        sql + " MAXVALUE #{maxval}"
      end
    end
  end
end
