# frozen_string_literal: true

module Gitlab
  module Database
    module Partitioning
      class PartitionBuildTraceMetadata
        TABLE_NAME = :ci_build_trace_metadata
        ROUTING_TABLE_NAME = :p_ci_build_trace_metadata
        FK_NAME = :fk_21d25cac1a_p

        def execute
          return if ::Feature.disabled?(:partition_ci_build_trace_metadata, :instance)
          return if already_partitioned?

          remove_foreign_key

          with_lock_retries do
            connection.drop_table(TABLE_NAME)

            connection.execute(<<~SQL.squish)
              CREATE TABLE IF NOT EXISTS #{TABLE_NAME}
                PARTITION OF #{ROUTING_TABLE_NAME}
                FOR VALUES IN (100, 101, 102);
            SQL
          end
        end

        private

        def already_partitioned?
          ::Gitlab::Database::SharedModel.using_connection(connection) do
            ::Gitlab::Database::PostgresPartition
              .for_parent_table(ROUTING_TABLE_NAME)
              .partition_exists?(TABLE_NAME)
          end
        end

        def remove_foreign_key
          return unless foreign_key_exists?(TABLE_NAME, name: FK_NAME)

          with_lock_retries do
            connection.execute("LOCK TABLE p_ci_job_artifacts, #{TABLE_NAME} IN ACCESS EXCLUSIVE MODE")
            connection.remove_foreign_key(TABLE_NAME, name: FK_NAME)
          end
        end

        def foreign_key_exists?(source, name:)
          ::Gitlab::Database::SharedModel.using_connection(connection) do
            ::Gitlab::Database::PostgresForeignKey
              .by_constrained_table_name_or_identifier(source)
              .by_name(name)
              .exists?
          end
        end

        def with_lock_retries(&)
          args = {
            connection: connection,
            klass: self.class,
            logger: ::Gitlab::BackgroundMigration::Logger,
            allow_savepoints: true,
            timing_configuration: [
              [5.seconds, 2.minutes],
              [7.seconds, 3.minutes],
              [7.seconds, 3.minutes]
            ]
          }

          ::Gitlab::Database::WithLockRetries.new(**args)
            .run(raise_on_exhaustion: true, &)
        end

        def connection
          ::Ci::ApplicationRecord.connection
        end
      end
    end
  end
end
