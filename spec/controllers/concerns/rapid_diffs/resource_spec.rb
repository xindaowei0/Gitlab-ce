# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RapidDiffs::Resource, type: :controller, feature_category: :source_code_management do
  subject(:controller) do
    Class.new(ApplicationController) do
      include RapidDiffs::Resource

      def call_diffs_resource
        diffs_resource
      end

      def call_complete_diff_path
        complete_diff_path
      end

      def call_email_format_path
        email_format_path
      end

      def call_diff_file_component(args)
        diff_file_component(args)
      end

      def call_find_diff_file(extra_options, old_path, new_path)
        find_diff_file(extra_options, old_path, new_path)
      end

      def call_expand_diff_file_to_full!(diff_file)
        expand_diff_file_to_full!(diff_file)
      end

      def call_convert_expand_lines(diff_lines, blob_lines)
        convert_expand_lines(diff_lines, blob_lines)
      end

      def call_blob_too_large?(blob)
        blob_too_large?(blob)
      end

      def with_custom_diff_options
        yield({})
      end
    end
  end

  let_it_be(:offset) { 5 }
  let_it_be(:diff_view) { :inline }
  let_it_be(:sha) { "913c66a37b4a45b9769037c55c2d238bd0942d2e" }
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:commit) { project.commit_by(oid: sha) }

  describe '#diffs_resource' do
    it 'raises NotImplementedError' do
      expect do
        controller.new.call_diffs_resource
      end.to raise_error(NotImplementedError)
    end
  end

  describe '#complete_diff_path' do
    it 'returns nil' do
      expect(controller.new.call_complete_diff_path).to be_nil
    end
  end

  describe '#email_format_path' do
    it 'returns nil' do
      expect(controller.new.call_email_format_path).to be_nil
    end
  end

  describe '#diff_file_component' do
    it 'initializes a DiffFileComponent with the given arguments' do
      args = { parallel_view: :parallel }

      expect(RapidDiffs::DiffFileComponent).to receive(:new).with(**args)

      controller.new.call_diff_file_component(args)
    end
  end

  describe '#find_diff_file' do
    let(:controller_instance) { controller.new }
    let(:diff_file) { instance_double(Gitlab::Git::Diff) }
    let(:diff_files) { [diff_file] }
    let(:diffs_resource) { instance_double(Gitlab::Diff::FileCollection::Base, diff_files: diff_files) }
    let(:extra_options) { { expanded: true } }
    let(:old_path) { 'old_path.rb' }
    let(:new_path) { 'new_path.rb' }

    before do
      allow(controller_instance).to receive(:diffs_resource).with(
        hash_including(paths: [old_path, new_path], expanded: true)
      ).and_return(diffs_resource)
    end

    it 'calls diffs_resource with merged options and returns the first diff file' do
      expect(controller_instance.call_find_diff_file(extra_options, old_path, new_path)).to eq(diff_file)
    end
  end

  describe '#expand_diff_file_to_full!' do
    let(:controller_instance) { controller.new }
    let(:diff_file) { commit.diffs.diff_files.find(&:text?) }

    it 'expands the diff file with full blob content' do
      controller_instance.call_expand_diff_file_to_full!(diff_file)

      expect(diff_file.highlighted_diff_lines).not_to be_nil
    end

    context 'when blob is binary' do
      let(:diff_file) { commit.diffs.diff_files.find(&:binary?) }

      it 'does not expand the diff file' do
        expect(diff_file).not_to receive(:highlighted_diff_lines=)

        controller_instance.call_expand_diff_file_to_full!(diff_file)
      end
    end

    context 'when both blobs are nil' do
      before do
        allow(diff_file).to receive_messages(new_blob: nil, old_blob: nil)
      end

      it 'does not expand the diff file' do
        expect(diff_file).not_to receive(:highlighted_diff_lines=)

        controller_instance.call_expand_diff_file_to_full!(diff_file)
      end
    end
  end

  describe '#convert_expand_lines' do
    let(:controller_instance) { controller.new }

    context 'with match lines in the middle' do
      let(:diff_lines) do
        [
          Gitlab::Diff::Line.new('line 1', 'new', 0, nil, 1),
          Gitlab::Diff::Line.new('', 'match', 1, nil, nil),
          Gitlab::Diff::Line.new('line 5', 'old', 2, 5, 5)
        ]
      end

      let(:blob_lines) do
        [
          Gitlab::Diff::Line.new('line 1', nil, 0, 1, 1),
          Gitlab::Diff::Line.new('line 2', nil, 1, 2, 2),
          Gitlab::Diff::Line.new('line 3', nil, 2, 3, 3),
          Gitlab::Diff::Line.new('line 4', nil, 3, 4, 4),
          Gitlab::Diff::Line.new('line 5', nil, 4, 5, 5),
          Gitlab::Diff::Line.new('line 6', nil, 5, 6, 6)
        ]
      end

      it 'replaces match lines with blob lines' do
        result = controller_instance.call_convert_expand_lines(diff_lines, blob_lines)

        expect(result.size).to eq(5)
        expect(result[0]).to eq(diff_lines[0])  # new line at pos 1
        expect(result[1]).to eq(blob_lines[1])  # blob line at pos 2
        expect(result[2]).to eq(blob_lines[2])  # blob line at pos 3
        expect(result[3]).to eq(blob_lines[3])  # blob line at pos 4
        expect(result[4]).to eq(diff_lines[2])  # old line at pos 5
      end
    end

    context 'with no match lines' do
      let(:diff_lines) do
        [
          Gitlab::Diff::Line.new('line 1', 'new', 0, nil, 1),
          Gitlab::Diff::Line.new('line 2', 'old', 1, 2, nil)
        ]
      end

      let(:blob_lines) do
        [
          Gitlab::Diff::Line.new('line 1', nil, 0, 1, 1),
          Gitlab::Diff::Line.new('line 2', nil, 1, 2, 2)
        ]
      end

      it 'returns diff lines as-is' do
        result = controller_instance.call_convert_expand_lines(diff_lines, blob_lines)

        expect(result).to eq(diff_lines)
      end
    end

    context 'with match line at the beginning' do
      let(:diff_lines) do
        [
          Gitlab::Diff::Line.new('', 'match', 0, nil, nil),
          Gitlab::Diff::Line.new('line 3', 'new', 1, nil, 3)
        ]
      end

      let(:blob_lines) do
        [
          Gitlab::Diff::Line.new('line 1', nil, 0, 1, 1),
          Gitlab::Diff::Line.new('line 2', nil, 1, 2, 2),
          Gitlab::Diff::Line.new('line 3', nil, 2, 3, 3)
        ]
      end

      it 'expands from the beginning' do
        result = controller_instance.call_convert_expand_lines(diff_lines, blob_lines)

        expect(result.size).to eq(3)
        expect(result[0]).to eq(blob_lines[0])  # blob line at pos 1
        expect(result[1]).to eq(blob_lines[1])  # blob line at pos 2
        expect(result[2]).to eq(diff_lines[1])  # new line at pos 3
      end
    end

    context 'with empty diff lines' do
      let(:diff_lines) { [] }
      let(:blob_lines) do
        [
          Gitlab::Diff::Line.new('line 1', nil, 0, 1, 1),
          Gitlab::Diff::Line.new('line 2', nil, 1, 2, 2)
        ]
      end

      it 'returns empty array' do
        result = controller_instance.call_convert_expand_lines(diff_lines, blob_lines)

        expect(result).to eq([])
      end
    end
  end

  describe '#blob_too_large?' do
    let(:controller_instance) { controller.new }
    let(:blob) { instance_double(Blob) }

    context 'when blob size is within limit' do
      before do
        allow(blob).to receive(:raw_size).and_return(Gitlab::CurrentSettings.diff_max_patch_bytes - 1)
      end

      it 'returns false' do
        expect(controller_instance.call_blob_too_large?(blob)).to be false
      end
    end

    context 'when blob size equals limit' do
      before do
        allow(blob).to receive(:raw_size).and_return(Gitlab::CurrentSettings.diff_max_patch_bytes)
      end

      it 'returns false' do
        expect(controller_instance.call_blob_too_large?(blob)).to be false
      end
    end

    context 'when blob size exceeds limit' do
      before do
        allow(blob).to receive(:raw_size).and_return(Gitlab::CurrentSettings.diff_max_patch_bytes + 1)
      end

      it 'returns true' do
        expect(controller_instance.call_blob_too_large?(blob)).to be true
      end
    end
  end
end
