# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Cleanup::RemoteCiSecureFiles, feature_category: :geo_replication do
  include_examples 'remote object storage cleaner' do
    let(:bucket_name) { 'ci_secure_files' }
    let(:model_class) { ::Ci::SecureFile }
    let(:stub_object_storage_uploader_for_cleaner) { stub_ci_secure_file_object_storage }
    let(:model_with_file) { create(:ci_secure_file, :remote_store) }
    let(:tracked_file_path) { model_with_file.file.path }
    let(:unknown_path_format_file_path) { 'foo/bar' }
    let(:untracked_valid_file_path) do
      "#{non_existing_project_hashed_path}/secure_files/123/secret.key"
    end
  end

  describe '#query_for_row_tracking_the_file' do
    let(:cleaner) { described_class.new }
    let(:file_path) do
      '4e/07/4e07408562bedb8b60ce05c1decfe3ad16b72230967de01f640b7e4729b49fce/secure_files/123/secret.key'
    end

    it 'generates a query based on file path components' do
      query = cleaner.send(:query_for_row_tracking_the_file, file_path)

      expect(query.to_sql).to include("WHERE \"ci_secure_files\".\"id\" = 123")
      expect(query.to_sql).to include("\"ci_secure_files\".\"file\" = 'secret.key'")
    end
  end

  describe '#expected_file_path_format_regexp' do
    let(:cleaner) { described_class.new }

    it 'validates correct secure file paths' do
      valid_path = '4e/07/4e07408562bedb8b60ce05c1decfe3ad16b72230967de01f640b7e4729b49fce/secure_files/123/secret.key'
      expect(valid_path).to match(cleaner.send(:expected_file_path_format_regexp))
    end

    it 'rejects invalid file paths' do
      invalid_path = 'invalid/path/format.key'
      expect(invalid_path).not_to match(cleaner.send(:expected_file_path_format_regexp))
    end
  end
end
