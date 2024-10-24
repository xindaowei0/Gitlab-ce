# frozen_string_literal: true

require 'spec_helper'
require 'active_support/testing/stream'

RSpec.describe Gitlab::Database::BigintConversionGenerator, :migration,
  feature_category: :continuous_integration do
  include ActiveSupport::Testing::Stream
  include MigrationsHelpers

  before do
    ActiveRecord::Schema.define do
      create_table :_test_tmp_int4_table, id: :integer, force: :cascade do |t|
        t.integer :user_id
        t.integer :project_id
      end
    end
  end

  after do
    FileUtils.rm_rf(destination_root)

    table(:schema_migrations).where(version: migrations.map(&:version)).delete_all

    active_record_base.connection.execute(<<~SQL)
      DROP TABLE #{table_name};
    SQL
  end

  let(:table_name) { :_test_tmp_int4_table }
  let(:generator_config) { { destination_root: destination_root } }
  let(:generator_args) { %W[--table #{table_name}] }

  it 'generates the bigint conversion column' do
    run_generator

    expect(migrations.sort_by(&:version).map(&:name)).to eq(%w[
      InitializeBigintConversionForTestTmpInt4TableOnId
      QueueBackfillBigintConversionForTestTmpInt4TableOnId
    ])

    schema_migrate_up!

    expect(active_record_base.connection.columns(table_name).map(&:name)).to include('id_convert_to_bigint')
  end

  context 'when args contains multiple columns' do
    let(:generator_args) { %W[--table #{table_name} --columns id,user_id,project_id] }

    it 'generates the bigint conversion columns' do
      run_generator

      expect(migrations.sort_by(&:version).map(&:name)).to eq(%w[
        InitializeBigintConversionForTestTmpInt4TableOnIdUserId
        QueueBackfillBigintConversionForTestTmpInt4TableOnIdUserId
      ])

      schema_migrate_up!

      column_names = active_record_base.connection.columns(table_name).map(&:name)
      expect(column_names).to include('id_convert_to_bigint')
      expect(column_names).to include('user_id_convert_to_bigint')
      expect(column_names).to include('project_id_convert_to_bigint')
    end
  end

  private

  def run_generator(args = generator_args, config = generator_config)
    described_class.start(args, config)
  end

  # We want to execute only the newly generated migrations
  def migrations_paths
    [File.join(destination_root, 'db', 'post_migrate')]
  end

  def destination_root
    File.expand_path("../tmp", __dir__)
  end

  # There is no need to migrate down before executing the tests because these
  # migrations were not already executed and we don't need to run it after
  # the tests because we're removing the tables.
  def schema_migrate_down!
    # no-op
  end
end
