# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::DbStatsActivity, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output) { Gitlab::Database::Sos::Output.new(temp_directory, mode: :directory) }
  let(:expected_file_path) { File.join(output_file_path, "#{query}.csv") }
  let(:handler) { described_class.new(output) }

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#run' do
    it 'executes each query successfully and writes results to CSV' do
      handler.run

      described_class::QUERIES.each do |query|
        file_path = File.join(temp_directory, "#{query}.csv")
        expect(File.exist?(file_path)).to be true
        expect(File.size(file_path)).to be > 0

        csv_content = CSV.read(file_path)
        expect(csv_content).not_to be_empty
        expect(csv_content.first).to be_an(Array)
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
        when :pg_constraints
          expect(result.fields).to eq %w[table_name constraint_name constraint_definition]
        when :pg_role_db_setting
          expect(result.fields).to eq %w[setdatabase setrole setconfig]
        when :read_replica_count
          expect(result.fields).to eq %w[replica_count]
        when :pg_show_all_settings
          expect(result.fields).to eq %w[name setting description]
        when :bbm_status
          expect(result.fields).to eq %w[job_class_name table_name column_name job_arguments]
        when :platform_info
          expect(result.fields).to eq %w[key value]
        end
      end
    end
  end
end
