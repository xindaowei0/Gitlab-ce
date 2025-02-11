# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::DbLoopStatsActivity, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output) { Gitlab::Database::Sos::Output.new(temp_directory, mode: :directory) }
  let(:name) { 'test_db' }
  let(:connection) { ApplicationRecord.connection }
  let(:handler) { described_class.new(connection, name, output) }
  let(:query) { :pg_stat_user_indexes }
  let(:query_sql) { Gitlab::Database::Sos::DbStatsQueries.pg_stat_user_indexes }
  let(:result) { ApplicationRecord.connection.execute(query_sql) }

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#run' do
    let(:duration) { 2.seconds }
    let(:time_interval) { 0.01.seconds }

    before do
      stub_const("#{described_class}::DURATION", duration)
      stub_const("#{described_class}::TIME", time_interval)

      allow(handler).to receive(:execute_query).and_return(result)
      allow(handler).to receive(:write_to_csv)
      allow(handler).to receive(:sleep)
    end

    it "executes queries and writes to CSV files for the specified duration" do
      handler.run
      expect(handler).to have_received(:execute_query).with(query).at_least(:once)
      expect(handler).to have_received(:write_to_csv).with(query, result).at_least(:once)
      expect(handler).to have_received(:sleep).with(time_interval).at_least(:once)
    end

    it 'executes queries and writes to CSV files for the specified duration until INT signal is received' do
      execution_count = 0

      allow(handler).to receive(:execute_query) do
        execution_count += 1
        allow(handler).to receive(:trap).with("INT").and_yield if execution_count > 1
        result
      end

      handler.run
      expect(handler).to have_received(:execute_query).with(query).at_least(:once)
      expect(handler).to have_received(:write_to_csv).with(query, result).at_least(:once)
      expect(handler).to have_received(:sleep).with(time_interval).at_least(:once)
    end
  end

  describe '#write_to_csv' do
    it 'creates nested CSV files with timestamps' do
      described_class::QUERIES.each do |query|
        handler.write_to_csv(query, result)
        output.finish
        csv_file = Dir.glob(File.join(temp_directory, name, query.to_s, '*.csv'))
        expect(csv_file).not_to be_empty
        csv_content = File.read(csv_file.first)
        expect(csv_content).to include('timestamp')
      end
    end
  end

  describe 'individual queries' do
    described_class::QUERIES.each do |query|
      it "successfully executes and returns results for #{query}" do
        result = handler.execute_query(query)

        expect(result).to be_a(PG::Result)
        expect(result.nfields).to be > 0

        case query
        when :table_relation_size
          expect(result.fields).to eq %w[relation total_size]
        when :pg_lock_stat_activity
          expect(result.fields).to include("pid", "usename", "application_name", "client_addr")
        when :pg_stat_user_tables
          expect(result.fields).to include("relid", "schemaname", "relname", "seq_scan")
        when :pg_stat_user_indexes
          expect(result.fields).to include("relid", "indexrelid", "schemaname", "relname")
        when :pg_statio_user_tables
          expect(result.fields).to include("relid", "schemaname", "relname", "heap_blks_read")
        when :pg_statio_user_indexes
          expect(result.fields).to include("relid", "indexrelid", "schemaname", "relname", "idx_blks_read")
        end
      end
    end
  end
end
