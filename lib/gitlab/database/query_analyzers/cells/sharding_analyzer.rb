# frozen_string_literal: true

module Gitlab
  module Database
    module QueryAnalyzers
      module Cells
        # The purpose of this analyzer is to detect queries missing partition_id clause
        # when selecting, inserting, updating or deleting data.
        class ShardingAnalyzer < Database::QueryAnalyzers::Base
          PartitionIdMissingError = Class.new(QueryAnalyzerError)

          TABLES_WITH_SHARDING_KEYS = Gitlab::Database::Dictionary.entries.select(&:sharding_key)

          ROUTING_TABLES = TABLES_WITH_SHARDING_KEYS.map(&:table_name)

          class << self
            def enabled?
              true
            end

            def analyze(parsed)
              analyze_partition_id_presence(parsed)
            end

            private

            def analyze_partition_id_presence(parsed)
              detected = ROUTING_TABLES & (parsed.pg.dml_tables + parsed.pg.select_tables)
              return if detected.none?

              if insert_query?(parsed)
                return if insert_include_partition_id?(parsed)

                raise PartitionIdMissingError.new(
                  "Detected query against a partitioned table without sharding key"
                )
              else
                detected_with_selected_columns = parsed_detected_tables(parsed, detected)

                sharding_key_missing!(detected_with_selected_columns, parsed)
              end
            rescue PartitionIdMissingError => e
              ::Gitlab::ErrorTracking.log_exception(
                e,
                sql: parsed.sql,
                fingerprint: parsed.fingerprint
              )
            end

            def parsed_detected_tables(parsed, routing_tables)
              parsed.pg.filter_columns.each_with_object(Hash.new { |h, k| h[k] = [] }) do |item, hash|
                table_name = item[0] || routing_tables[0]
                column_name = item[1]

                hash[table_name] << column_name if routing_tables.include?(table_name)
              end
            end

            def sharding_key_missing!(result, parsed)
              tables_involved_missing_sharding_keys = {}

              result.each do |routing_table, columns|
                sharding_keys = Gitlab::Database::Dictionary.any_entry(routing_table).sharding_key.keys + ["id"]

                if (sharding_keys & columns).blank?
                  tables_involved_missing_sharding_keys[routing_table] = sharding_keys
                end
              end

              if tables_involved_missing_sharding_keys.present?
                raise PartitionIdMissingError.new(
                  "Detected query against a partitioned table without sharding key"
                )
              end
            rescue PartitionIdMissingError => e
              ::Gitlab::ErrorTracking.log_exception(
                e,
                sql: parsed.sql,
                fingerprint: parsed.pg.fingerprint,
                tables: tables_involved_missing_sharding_keys
              )
            end

            def insert_query?(parsed)
              parsed.sql.start_with?('INSERT')
            end

            def insert_include_partition_id?(parsed)
              filtered_columns_on_insert(parsed).include?('partition_id')
            end

            def filtered_columns_on_insert(parsed)
              result = parsed.pg.tree.to_h.dig(:stmts, 0, :stmt, :insert_stmt, :cols).map do |h|
                h.dig(:res_target, :name)
              end

              result || []
            end
          end
        end
      end
    end
  end
end
