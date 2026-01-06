# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::PipelineArtifactUploader do
  let(:pipeline_artifact) { create(:ci_pipeline_artifact) }
  let(:uploader) { described_class.new(pipeline_artifact, :file) }

  subject { uploader }

  it_behaves_like "builds correct paths",
    store_dir: %r[\h{2}/\h{2}/\h{64}/pipelines/\d+/artifacts/\d+],
    cache_dir: %r{artifacts/tmp/cache},
    work_dir: %r{artifacts/tmp/work}

  context 'when object store is REMOTE' do
    before do
      stub_artifacts_object_storage(described_class)
    end

    include_context 'with storage', described_class::Store::REMOTE

    it_behaves_like 'builds correct paths', store_dir: %r[\h{2}/\h{2}/\h{64}/pipelines/\d+/artifacts/\d+]
  end

  context 'when file is stored in valid local_path' do
    let(:file) do
      fixture_file_upload('spec/fixtures/pipeline_artifacts/code_coverage.json', 'application/json')
    end

    before do
      uploader.store!(file)
    end

    subject { uploader.file.path }

    it { is_expected.to match(%r[#{uploader.root}/#{uploader.class.base_dir}\h{2}/\h{2}/\h{64}/pipelines/#{pipeline_artifact.pipeline_id}/artifacts/#{pipeline_artifact.id}/code_coverage.json]) }
  end

  describe 'conditional encryption' do
    let(:test_content) { [{ key: 'TEST_VAR', value: 'test_value' }].to_json }

    context 'when file_type is pipeline_variables' do
      let(:pipeline_artifact) { create(:ci_pipeline_artifact, :with_pipeline_variables) }
      let(:uploader) { pipeline_artifact.file }

      it 'encrypts the stored file' do
        expect(uploader.file.read).not_to eq(test_content)
      end

      it 'decrypts the file when reading' do
        expect(uploader.read).to eq(test_content)
      end
    end

    context 'when file_type is code_coverage' do
      let(:pipeline_artifact) { create(:ci_pipeline_artifact, :with_coverage_report) }
      let(:uploader) { pipeline_artifact.file }

      it 'does not encrypt content' do
        expect(uploader.file.read).to eq(uploader.read)
      end
    end
  end

  describe '#encryption_key' do
    let(:pipeline_artifact) { create(:ci_pipeline_artifact, file_type: :pipeline_variables) }

    it 'derives key from project_id only' do
      expected_key = OpenSSL::HMAC.digest(
        'SHA256',
        Gitlab::Application.credentials.db_key_base,
        "pipeline_vars:#{pipeline_artifact.project_id}"
      )

      expect(uploader.send(:encryption_key)).to eq(expected_key)
    end
  end
end
