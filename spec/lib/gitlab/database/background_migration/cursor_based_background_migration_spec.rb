# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Cursor based batched background migrations', feature_category: :database do
  include Gitlab::Database::DynamicModelHelpers
  let(:connection) { ApplicationRecord.connection }
  let(:table_name) { :_test_cursor_batching }
  let(:model) { define_batchable_model(table_name, connection: connection) }

  let(:batching_strategy) do
    stub_const('Gitlab::BackgroundMigration::BatchingStrategies::TestCursorStrategy',
      Class.new(Gitlab::BackgroundMigration::BatchingStrategies::BaseCursorBatchingStrategy) do
        include Gitlab::Database::DynamicModelHelpers
        def next_cursor_batch_range(table_name, prev_batch_end_cursor:, batch_size:, job_arguments:, job_class:) # rubocop:disable Lint/UnusedMethodArgument -- method signature needs to be maintained
          model = define_batchable_model(table_name, connection: connection, base_class: ApplicationRecord)
          scope = model.order(:id_a, :id_b)

          scope, success = Gitlab::Pagination::Keyset::SimpleOrderBuilder.build(scope)
          raise 'Failed to construct a keyset order' unless success

          order = Gitlab::Pagination::Keyset::Order.extract_keyset_order_object(scope)

          cursor_bounds = nil

          Gitlab::Pagination::Keyset::Iterator.new(scope: model.order(order), # rubocop:disable Lint/UnreachableLoop -- pulling one batch out
            cursor: prev_batch_end_cursor.columns
          ).each_batch(of: batch_size) do |batch|
            first_record = batch.first
            last_record = batch.last

            # If for some reason the batch is empty, skip
            break unless first_record && last_record

            first_cursor = order.cursor_attributes_for_node(first_record).transform_values(&:to_i)
            last_cursor = order.cursor_attributes_for_node(last_record).transform_values(&:to_i)
            cursor_bounds = [Gitlab::Database::Cursor.new(first_cursor), Gitlab::Database::Cursor.new(last_cursor)]
            break
          end

          cursor_bounds
        end
      end)
  end

  let(:batching_strategy_name) { batching_strategy.name.demodulize }

  let(:background_migration_job_class) do
    stub_const('Gitlab::BackgroundMigration::TestCursorMigration',
      Class.new(Gitlab::BackgroundMigration::CursorBatchedMigrationJob) do
        def perform
          each_sub_batch do |relation|
            # Want to relation.update_all(backfilled: true)
            # But rails doesn't know what to use as the primary key when transforming that to
            #   UPDATE .. WHERE <pk> IN (subquery) because the primary key is composite
            # So it generates invalid sql UPDATE ... WHERE <table_name>."" IN (subquery)
            # Instead build our own
            connection.execute(<<~SQL)
              UPDATE #{batch_table}
              SET backfilled = true
              WHERE (id_a, id_b) IN (#{relation.select(:id_a, :id_b).to_sql})
            SQL
          end
        end

        def base_relation
          model = define_batchable_model(batch_table, connection: connection)

          cursor_expression = Arel::Nodes::Grouping.new([model.arel_table[:id_a], model.arel_table[:id_b]])

          cursor_gteq_start = cursor_expression.gteq(arel_for_cursor(start_cursor))
          cursor_lteq_end = cursor_expression.lteq(arel_for_cursor(end_cursor))

          where_condition = Arel::Nodes::And.new([cursor_gteq_start, cursor_lteq_end])

          model.where(where_condition)
        end

        def each_sub_batch
          model = define_batchable_model(batch_table, connection: connection, base_class: ApplicationRecord)

          scope = model.order(:id_a, :id_b)

          scope, success = Gitlab::Pagination::Keyset::SimpleOrderBuilder.build(scope)
          order = Gitlab::Pagination::Keyset::Order.extract_keyset_order_object(scope)
          raise 'Failed to construct a keyset order' unless success

          Gitlab::Pagination::Keyset::Iterator.new(scope: base_relation.order(order))
                                              .each_batch(of: sub_batch_size) do |sub_batch|
            yield sub_batch
          end
        end

        private

        def arel_for_cursor(cursor)
          model = define_batchable_model(batch_table, connection: connection)
          Arel::Nodes::Grouping.new([
            Arel::Nodes.build_quoted(cursor['id_a'], model.arel_table[:id_a]),
            Arel::Nodes.build_quoted(cursor['id_b'], model.arel_table[:id_b])
          ])
        end
      end)
  end

  let(:background_migration_name) { background_migration_job_class.name.demodulize }

  let(:background_migration_job_class_with_timeout) do
    stub_const('FailAfter', { attempts: 3 })
    stub_const('Gitlab::BackgroundMigration::TestCursorMigrationWithTimeout',
      Class.new(Gitlab::BackgroundMigration::CursorBatchedMigrationJob) do
        def perform
          each_sub_batch do |relation|
            # If this is the first sub-batch of the first outer batch, raise an exception
            # to simulate a timeout three times, so that the outer batch will be split and retried.
            if start_cursor.values_at('id_a', 'id_b') == [0, 1] && -1 <= FailAfter[:attempts] -= 1
              raise ActiveRecord::StatementTimeout, 'batch 1 sub-batch 1 timed out'
            end

            # Want to relation.update_all(backfilled: true)
            # But rails doesn't know what to use as the primary key when transforming that to
            #   UPDATE .. WHERE <pk> IN (subquery) because the primary key is composite
            # So it generates invalid sql UPDATE ... WHERE <table_name>."" IN (subquery)
            # Instead build our own
            connection.execute(<<~SQL)
              UPDATE #{batch_table}
              SET backfilled = true
              WHERE (id_a, id_b) IN (#{relation.select(:id_a, :id_b).to_sql})
            SQL
          end
        end

        def base_relation
          model = define_batchable_model(batch_table, connection: connection)

          cursor_expression = Arel::Nodes::Grouping.new([model.arel_table[:id_a], model.arel_table[:id_b]])

          cursor_gteq_start = cursor_expression.gteq(arel_for_cursor(start_cursor))
          cursor_lteq_end = cursor_expression.lteq(arel_for_cursor(end_cursor))

          where_condition = Arel::Nodes::And.new([cursor_gteq_start, cursor_lteq_end])

          model.where(where_condition)
        end

        def each_sub_batch
          model = define_batchable_model(batch_table, connection: connection, base_class: ApplicationRecord)

          scope = model.order(:id_a, :id_b)

          scope, success = Gitlab::Pagination::Keyset::SimpleOrderBuilder.build(scope)
          order = Gitlab::Pagination::Keyset::Order.extract_keyset_order_object(scope)
          raise 'Failed to construct a keyset order' unless success

          Gitlab::Pagination::Keyset::Iterator.new(scope: base_relation.order(order))
                                              .each_batch(of: sub_batch_size) do |sub_batch|
            yield sub_batch
          end
        end

        private

        def arel_for_cursor(cursor)
          model = define_batchable_model(batch_table, connection: connection)
          Arel::Nodes::Grouping.new([
            Arel::Nodes.build_quoted(cursor['id_a'], model.arel_table[:id_a]),
            Arel::Nodes.build_quoted(cursor['id_b'], model.arel_table[:id_b])
          ])
        end
      end)
  end

  let(:background_migration_with_timeout_name) { background_migration_job_class_with_timeout.name.demodulize }

  before do
    connection.execute(<<~SQL)
      create table _test_cursor_batching (
        id_a bigint not null,
        id_b bigint not null,
        backfilled boolean not null default false,
        primary key (id_a, id_b)
      );
      insert into _test_cursor_batching(id_a, id_b)
      select i / 10, i % 10
      from generate_series(1, 1000) g(i);
    SQL
  end

  context 'when running a real cursor-based batched background migration' do
    let(:strategy_instance) { batching_strategy.new(connection: connection) }
    let(:migration) do
      create(:batched_background_migration, :active,
        job_class_name: background_migration_name,
        batch_class_name: batching_strategy_name,
        table_name: table_name,
        batch_size: 10,
        sub_batch_size: 5,
        min_cursor: Gitlab::Database::Cursor.new(id_a: 0, id_b: 0),
        max_cursor: Gitlab::Database::Cursor.new(id_a: 100, id_b: 9)
      )
    end

    let(:runner) { Gitlab::Database::BackgroundMigration::BatchedMigrationRunner.new(connection: connection) }

    it 'migrates correctly' do
      runner.run_entire_migration(migration)
      expect(model.where(backfilled: false).count).to eq(0)
      expect(migration.batched_jobs.count).to eq(100)
    end

    context 'when the last batch only has one row' do
      let(:migration) do
        create(:batched_background_migration, :active,
          job_class_name: background_migration_name,
          batch_class_name: batching_strategy_name,
          table_name: table_name,
          batch_size: 10,
          sub_batch_size: 1,
          min_cursor: Gitlab::Database::Cursor.new(id_a: 98, id_b: 9),
          max_cursor: Gitlab::Database::Cursor.new(id_a: 100, id_b: 1)
        )
      end

      it 'migrates correctly' do
        runner.run_entire_migration(migration)
        expect(model.where(backfilled: true).count).to eq(11)
        expect(migration.batched_jobs.count).to eq(2)
      end
    end
  end

  context 'when running a real cursor-based batched background migration that has a timeout' do
    let(:strategy_instance) { batching_strategy.new(connection: connection) }
    let(:migration) do
      create(:batched_background_migration, :active,
        job_class_name: background_migration_with_timeout_name,
        batch_class_name: batching_strategy_name,
        table_name: table_name,
        batch_size: 10,
        sub_batch_size: 5,
        min_cursor: Gitlab::Database::Cursor.new(id_a: 0, id_b: 0),
        max_cursor: Gitlab::Database::Cursor.new(id_a: 100, id_b: 9)
      )
    end

    let(:runner) { Gitlab::Database::BackgroundMigration::BatchedMigrationRunner.new(connection: connection) }

    it 'migrates correctly with one more job' do
      runner.run_entire_migration(migration)
      expect(model.where(backfilled: false).count).to eq(0)
      expect(migration.batched_jobs.count).to eq(101)
    end
  end
end
