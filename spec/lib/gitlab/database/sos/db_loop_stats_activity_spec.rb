# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::DbLoopStatsActivity, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output_file_path) { temp_directory }
  let(:output) { Gitlab::Database::Sos::Output.new(temp_directory, mode: :directory) }
  let(:db_name) { 'test_db' }
  let(:connection) { ApplicationRecord.connection }
  let(:handler) { described_class.new(connection, db_name, output) }
  let(:query) { { pg_stat_user_indexes: "SELECT * FROM pg_stat_user_indexes;" } }
  let(:result) { ApplicationRecord.connection.execute(query[:pg_stat_user_indexes]) }
  let(:timestamp) { Time.zone.now.strftime("%Y%m%d_%H%M%S") }

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#run' do
    let(:duration) { 5.seconds }
    let(:time_interval) { 0 }
    let(:db_name) { 'test_db' }
    let(:connection) { ApplicationRecord.connection }

    before do
      stub_const("#{described_class}::DURATION", duration)
      stub_const("#{described_class}::TIME", time_interval)
    end

    it 'executes each query successfully and writes results to CSV' do
      handler.run

      described_class::QUERIES.each_key do |name|
        file_pattern = File.join(output_file_path, db_name, name.to_s, '*.csv')
        matching_files = Dir.glob(file_pattern)

        expect(matching_files).not_to be_empty, "No CSV files found for query #{name}"

        csv_content = CSV.read(matching_files.first)
        expect(csv_content.size).to be > 1, "CSV file for query #{name} is empty or only contains headers"
      end
    end

    it 'stops execution when INT signal is received' do
      allow(handler).to receive(:trap).with("INT").and_yield

      expect { Timeout.timeout(1) { handler.run } }.not_to raise_error
    end
  end

  describe 'individual queries' do
    described_class::QUERIES.each do |name, query|
      it "successfully executes and returns results for #{name}" do
        result = handler.execute_query(query)

        expect(result).to be_a(PG::Result)
        expect(result.nfields).to be > 0

        case name
        when :pg_stat_user_tables
          expect(result.fields).to include("relid", "schemaname", "relname", "seq_scan")
        when :pg_stat_user_indexes
          expect(result.fields).to include("relid", "indexrelid", "schemaname", "relname")
        when :pg_statio_user_tables
          expect(result.fields).to include("relid", "schemaname", "relname", "heap_blks_read")
        when :pg_statio_user_indexes
          expect(result.fields).to include("relid", "indexrelid", "schemaname", "relname", "idx_blks_read")
        when :table_relation_size
          expect(result.fields).to eq %w[relation total_size]
        when :pg_lock_stat_activity
          expect(result.fields).to include("pid", "usename", "application_name", "client_addr")
        end
      end
    end
  end
end
