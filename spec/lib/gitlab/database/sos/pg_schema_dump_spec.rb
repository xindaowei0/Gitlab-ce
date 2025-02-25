# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::PgSchemaDump, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output) { Gitlab::Database::Sos::Output.new(temp_directory, mode: :directory) }
  let(:db_name) { 'test_db' }
  let(:connection) { ApplicationRecord.connection }
  let(:handler) { described_class.new(connection, db_name, output) }

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#initialize' do
    it 'sets the attributes' do
      expect(handler.connection).to eq(connection)
      expect(handler.name).to eq(db_name)
      expect(handler.output).to eq(output)
    end
  end

  describe '#run' do
    it 'successfully creates a schema dump and writes results to an sql file' do
      handler.run
      file_path = File.join(temp_directory, db_name, "#{db_name}_schema_dump.sql")
      expect(File.exist?(file_path)).to be true
      expect(File.size(file_path)).to be > 0

      file_content = File.read(file_path)
      expect(file_content).not_to be_empty
    end

    context 'when an error occurs' do
      let(:error_message) { 'Something went wrong' }

      before do
        allow(output).to receive(:write_file).and_raise(StandardError.new(error_message))
      end

      it 'logs the error' do
        expect(Gitlab::AppLogger).to receive(:error).with(
          "Error writing schema dump for DB:#{db_name} " \
            "with error message:#{error_message}"
        )

        handler.run
      end
    end
  end
end
