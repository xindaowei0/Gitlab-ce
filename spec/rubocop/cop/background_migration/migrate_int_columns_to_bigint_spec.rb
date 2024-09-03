# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/background_migration/migrate_int_columns_to_bigint'

RSpec.describe RuboCop::Cop::BackgroundMigration::MigrateIntColumnsToBigint, feature_category: :database do
  context 'for non migrations' do
    before do
      allow(cop).to receive(:in_migration?).and_return(false)
    end

    it 'does not throw any offense' do
      expect_no_offenses(<<~RUBY)
        class BackfillBigintColumn < Gitlab::Database::Migration[2.1]
          restrict_gitlab_migration gitlab_schema: :gitlab_main

          TABLE = :merge_request_metrics
          COLUMNS = %i[id]

          def up
            backfill_conversion_of_integer_to_bigint(TABLE, COLUMNS, sub_batch_size: 200)
          end

          def down
            revert_backfill_conversion_of_integer_to_bigint(TABLE, COLUMNS)
          end
        end
      RUBY
    end
  end

  context 'for migrations' do
    before do
      allow(cop).to receive(:in_migration?).and_return(true)
      allow(cop).to receive(:version).and_return(version)
    end

    let(:msg) { format(described_class::MSG, version: version) }
    let(:version) { 20240830183434 }

    it 'throws an offense on using backfill_conversion_of_integer_to_bigint helper' do
      expect_offense(<<~RUBY)
        class BackfillBigintColumn < Gitlab::Database::Migration[2.1]
          restrict_gitlab_migration gitlab_schema: :gitlab_main

          TABLE = :merge_request_metrics
          COLUMNS = %i[id]

          def up
            backfill_conversion_of_integer_to_bigint(TABLE, COLUMNS, sub_batch_size: 200)
            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{msg}
          end

          def down
            revert_backfill_conversion_of_integer_to_bigint(TABLE, COLUMNS)
          end
        end
      RUBY
    end

    it 'throws an offense on using CopyColumnUsingBackgroundMigrationJob BBM' do
      expect_offense(<<~RUBY)
        class BackfillBigintColumn < Gitlab::Database::Migration[2.1]
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ #{msg}
          MIGRATION = "CopyColumnUsingBackgroundMigrationJob"
          DELAY_INTERVAL = 2.minutes
          BATCH_SIZE = 5000
          SUB_BATCH_SIZE = 500

          restrict_gitlab_migration gitlab_schema: :gitlab_main

          def up
            queue_batched_background_migration(
              MIGRATION,
              :vulnerability_reads,
              :id,
              job_interval: DELAY_INTERVAL,
              batch_size: BATCH_SIZE,
              sub_batch_size: SUB_BATCH_SIZE
            )
          end

          def down
            delete_batched_background_migration(MIGRATION, :vulnerability_reads, :id, [])
          end
        end
      RUBY
    end
  end
end
