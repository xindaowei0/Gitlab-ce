# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::PgStatStatementsSettings, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output) { Gitlab::Database::Sos::Output.new(temp_directory, mode: :directory) }
  let(:db_name) { 'test_db' }
  let(:connection) { ApplicationRecord.connection }
  let(:handler) { described_class.new(connection, db_name, output) }
  let(:query) { "select * from pg_stat_statements;" }

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#run' do
    context 'when pg_stats_statements is installed' do
      before do
        connection.execute('CREATE EXTENSION IF NOT EXISTS pg_stat_statements;')
      end

      it "successfully writes the executed query results to CSV" do
        allow(handler).to receive(:pg_stat_statements_installed?).and_return(true)
        handler.run
        file_path = File.join(temp_directory, db_name, "pg_stat_statements", "*.csv")
        expect(Dir.glob(file_path).any?).to be true
      end
    end

    context 'when pg_stats_stements is not installed' do
      it "skips executing and writing to csv" do
        allow(handler).to receive(:pg_stat_statements_installed?).and_return(false)

        handler.run

        file_path = File.join(temp_directory, db_name, "pg_stat_statements.csv")
        expect(File.exist?(file_path)).to be false
      end
    end
  end

  describe 'pg_stat_statements query' do
    before do
      connection.execute('CREATE EXTENSION IF NOT EXISTS pg_stat_statements;')
    end

    it "successfully executes and returns results for pg_stats_statements" do
      allow(handler).to receive(:pg_stat_statements_installed?).and_return(true)

      result = handler.execute_query(query)
      expect(result).to be_a(PG::Result)
      expect(result.nfields).to be > 0
      expect(result.fields).to include("userid", "dbid", "toplevel")
    end
  end
end
