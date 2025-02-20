# frozen_string_literal: true

require 'spec_helper'
require 'gitlab/diff/diff_refs'

RSpec.describe Gitlab::Git::BlobPairsService, feature_category: :source_code_management do
  let(:repository) do
    instance_double(Gitlab::Git::Repository).tap do |repo|
      container = instance_double(Gitlab::Git::Container, repository: repo)
      allow(repo).to receive(:container).and_return(container)
    end
  end

  let(:diff_blobs) do
    [
      instance_double(::Gitlab::GitalyClient::DiffBlob, patch: 'diff1', over_patch_bytes_limit: false),
      instance_double(::Gitlab::GitalyClient::DiffBlob, patch: 'diff2', over_patch_bytes_limit: false)
    ]
  end

  let(:diff_refs) { instance_double(Gitlab::Diff::DiffRefs, base_sha: 'abc123', head_sha: 'def456') }
  let(:blob_pairs_service) { described_class.new(repository) }

  let(:changed_paths) do
    [
      instance_double(
        Gitlab::Git::ChangedPath,
        path: 'file1.rb',
        old_blob_id: 'old1', new_blob_id: 'new1',
        old_mode: '100644', new_mode: '100644',
        submodule_change?: false, new_file?: false, renamed_file?: false, deleted_file?: false, modified_file?: false
      ),
      instance_double(
        Gitlab::Git::ChangedPath,
        path: 'file2.py',
        old_blob_id: 'old2', new_blob_id: 'new2',
        old_mode: '100644', new_mode: '100644',
        submodule_change?: false, new_file?: false, renamed_file?: false, deleted_file?: false, modified_file?: false
      ),
      instance_double(
        Gitlab::Git::ChangedPath,
        path: 'submodule',
        old_blob_id: 'sub_old', new_blob_id: 'sub_new',
        old_mode: '100644', new_mode: '100644',
        submodule_change?: true, new_file?: false, renamed_file?: false, deleted_file?: false, modified_file?: true
      )
    ]
  end

  before do
    changed_paths.each do |mock|
      allow(mock).to receive_messages(
        new_path: mock.path,
        old_path: mock.path,
        old_blob_id: mock.old_blob_id,
        new_blob_id: mock.new_blob_id,
        old_mode: mock.old_mode,
        new_mode: mock.new_mode,
        submodule_change?: mock.submodule_change?,
        new_file?: mock.new_file?,
        renamed_file?: mock.renamed_file?,
        deleted_file?: mock.deleted_file?
      )
    end
  end

  describe '#diffs_by_changed_paths' do
    before do
      allow(repository).to receive_messages(find_changed_paths: changed_paths, diff_blobs: diff_blobs)
    end

    it 'fetches changed paths and processes them' do
      expect(repository).to receive(:find_changed_paths).with(
        array_including(an_instance_of(Gitlab::Git::DiffTree)),
        hash_including(find_renames: true)
      ).and_return(changed_paths)

      expect do
        blob_pairs_service.diffs_by_changed_paths(diff_refs, 0, 10) { |diff_files| diff_files }
      end.not_to raise_error
    end

    it 'creates correct diff files' do
      expect(repository).to receive(:diff_blobs).with(
        an_instance_of(Array),
        patch_bytes_limit: Gitlab::Git::Diff.patch_hard_limit_bytes
      ).and_return(diff_blobs)

      blob_pairs_service.diffs_by_changed_paths(diff_refs, 0, 10) do |diff_files|
        expect(diff_files.length).to eq(3)

        # Fix: Access the `.diff` attribute of Gitlab::Git::Diff objects
        expect(diff_files[0].diff.diff).to eq('diff1')
        expect(diff_files[1].diff.diff).to eq('diff2')
        expect(diff_files[2].diff.diff).to include('Subproject commit')
      end
    end

    it 'handles submodule changes correctly' do
      blob_pairs_service.diffs_by_changed_paths(diff_refs, 0, 10) do |diff_files|
        submodule_diff = diff_files.find { |diff| diff.new_path == 'submodule' }

        # Fix: Compare against the actual `diff` string inside the object
        expect(submodule_diff.diff.diff).to include("- Subproject commit sub_old")
        expect(submodule_diff.diff.diff).to include("+ Subproject commit sub_new")
      end
    end
  end
end
