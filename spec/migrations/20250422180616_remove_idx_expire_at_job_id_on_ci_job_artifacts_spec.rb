# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe RemoveIdxExpireAtJobIdOnCiJobArtifacts, feature_category: :ci_scaling do
  let(:parent_table_name) { described_class::TABLE_NAME }
  let(:parent_index_name) { find_matching_index_name(parent_table_name) }
  let(:migration) { described_class.new }

  describe '#up' do
    after do
      migration.down
    end

    it 'removes the correct indexes' do
      expect_original_indexes_to_exist(parent_index_name)

      migration.up

      expect_original_indexes_not_to_exist
    end

    context 'when a matching parent index does not exist' do
      it 'logs a warning and does not remove an index' do
        migration.remove_index(parent_table_name, name: parent_index_name)

        expect(migration).not_to receive(:remove_concurrent_partitioned_index_by_name)
        expect(Gitlab::AppLogger).to receive(:warn).with(
          "Index not removed because it doesn't exist (this may be due to an aborted migration " \
            "or similar): table_name: #{parent_table_name}, index_definition: #{described_class::INDEX_DEFINITION}"
        )

        migration.up
      end
    end
  end

  describe '#down' do
    it 'restores the original parent and child indexes' do
      migration.remove_index(parent_table_name, name: parent_index_name)

      migration.down

      expect_original_indexes_to_exist(parent_index_name)
    end

    context 'when a matching parent index already exists' do
      it 'logs a warning and does not add an index' do
        expect_original_indexes_to_exist(parent_index_name)

        expect(migration).not_to receive(:add_concurrent_index)
        expect(migration).not_to receive(:add_index)
        expect(Gitlab::AppLogger).to receive(:warn).with(
          "Index not created because it already exists (this may be due to an aborted " \
            "migration or similar): table_name: #{parent_table_name}, index_name: #{parent_index_name}"
        )

        migration.down
      end
    end
  end

  private

  def find_matching_index_name(table_or_partition_identifier)
    index_columns = described_class::INDEX_COLUMNS.map(&:to_s)

    migration.indexes(table_or_partition_identifier).find do |index|
      index.columns == index_columns && index.where.nil?
    end&.name
  end

  def expect_original_indexes_to_exist(parent_index_name)
    expect(find_matching_index_name(parent_table_name)).to eq(parent_index_name)
    expect(find_matching_index_name(described_class::FIRST_PARTITION_NAME))
      .to eq(described_class::FIRST_PARTITION_INDEX_NAME)

    partitioned_table = Gitlab::Database::PostgresPartitionedTable.find_by_name_in_current_schema(parent_table_name)
    index_name_suffix = parent_index_name.delete_prefix("#{parent_table_name}_")

    partitioned_table.postgres_partitions.order(:name).each do |partition|
      next if partition.name == described_class::FIRST_PARTITION_NAME

      expected_partition_index_name = "#{partition.name}_#{index_name_suffix}"
      expect(find_matching_index_name(partition.identifier)).to eq(expected_partition_index_name)
    end
  end

  def expect_original_indexes_not_to_exist
    expect(find_matching_index_name(parent_table_name)).to be_nil
    expect(find_matching_index_name(described_class::FIRST_PARTITION_NAME)).to be_nil

    partitioned_table = Gitlab::Database::PostgresPartitionedTable.find_by_name_in_current_schema(parent_table_name)

    partitioned_table.postgres_partitions.order(:name).each do |partition|
      expect(find_matching_index_name(partition.identifier)).to be_nil
    end
  end
end
