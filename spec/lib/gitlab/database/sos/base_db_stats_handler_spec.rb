# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::BaseDbStatsHandler, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output_file_path) { temp_directory }
  let(:expected_file_path) { File.join(output_file_path, "#{query}.csv") }
  let(:output) { Gitlab::Database::Sos::Output.new(output_file_path, mode: :directory) }
  let(:handler) { described_class.new(output) }
  let(:query) { :pg_show_all_settings }
  let(:query_sql) { Gitlab::Database::Sos::DbStatsQueries.pg_show_all_settings }
  let(:result) { ApplicationRecord.connection.execute(query_sql) }

  before do
    allow(Gitlab::Database::Sos::DbStatsQueries).to receive(:pg_show_all_settings).and_return('SHOW ALL;')
  end

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#initialize' do
    it 'sets the output attribute' do
      expect(handler.output).to eq(output)
    end
  end

  describe '#execute_query' do
    it 'executes the query and returns the result' do
      result = handler.execute_query(query)
      expect(result).to be_an(PG::Result)
      expect(result.ntuples).to be > 0
    end
  end

  describe '#write_to_csv' do
    context 'when result has data' do
      it 'creates a CSV file with the correct headers and data' do
        handler.write_to_csv(query, result)
        output.finish

        expect(File.exist?(expected_file_path)).to be true

        csv_content = CSV.read(expected_file_path)

        expect(csv_content.first).to eq(%w[name setting description])

        block_size_row = csv_content.find { |row| row[0] == 'block_size' }

        expect(block_size_row).not_to be_nil
        # NOTE: 8192 bytes is the default value for the block size in Postgres so
        # it's safe to say this value will not change for us.
        expect(block_size_row[1]).to eq('8192')
      end
    end

    context 'when result is empty' do
      let(:empty_result) { [] }

      it 'creates an empty CSV file' do
        handler.write_to_csv(query, empty_result)
        output.finish

        expect(File.exist?(expected_file_path)).to be true
        expect(File.zero?(expected_file_path)).to be true
      end
    end
  end
end
