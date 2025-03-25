# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Sos::PlatformConfigInfo, feature_category: :database do
  let(:temp_directory) { Dir.mktmpdir }
  let(:output) { Gitlab::Database::Sos::Output.new(temp_directory, mode: :directory) }
  let(:db_name) { 'test_db' }
  let(:connection) { ApplicationRecord.connection }
  let(:handler) { described_class.new(connection, db_name, output) }
  let(:file) { instance_double(File) }

  after do
    FileUtils.remove_entry(temp_directory)
  end

  describe '#run' do
    context "when query results and config info exists" do
      it 'successfully writes them to CSV' do
        handler.run

        file_path = File.join(temp_directory, db_name, "platform_config.csv")
        expect(File.exist?(file_path)).to be true
        csv_content = CSV.read(file_path)
        expect(csv_content.first).to eq(%w[source key value])
      end
    end

    context 'when an error occurs' do
      let(:message)  { "Something went wrong" }

      before do
        allow(output).to receive(:write_file).and_raise(StandardError.new(message))
      end

      it 'logs the error' do
        expected_error = "Error writing platform config info for DB:#{db_name} " \
          "with error message:#{message}"
        expect(Gitlab::AppLogger).to receive(:error).with(expected_error)
        handler.run
      end
    end
  end
end
