# frozen_string_literal: true

module Gitlab
  module Cell
    module Metrics
      class SequencesMetrics < Base
        class << self
          def execute
            new.execute
          end
        end

        def execute
          return unless enabled?

          Gitlab::Database::EachDatabase.each_connection do |connection, db|
            sequences(connection).each do |sequence|
              sequence_name, min_value, max_value, current_value = sequence

              metrics.fetch(:gauge_cell_sequences_current_value_metrics).set(
                { db: db, sequence_name: sequence_name, cell_name: cell_name }, current_value
              )

              metrics.fetch(:gauge_cell_sequences_max_value_metrics).set(
                { db: db, sequence_name: sequence_name, cell_name: cell_name }, max_value
              )

              metrics.fetch(:gauge_cell_sequences_min_value_metrics).set(
                { db: db, sequence_name: sequence_name, cell_name: cell_name }, min_value
              )
            end
          end
        end

        private

        def sequences(connection)
          connection.select_rows(
            <<~SQL
              SELECT DISTINCT(sequencename), min_value, max_value, last_value
              FROM pg_sequences
              WHERE schemaname = 'public'
            SQL
          )
        end
      end
    end
  end
end
