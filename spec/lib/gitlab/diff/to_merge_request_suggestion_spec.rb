# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Diff::ToMergeRequestSuggestion, feature_category: :vulnerability_management do
  describe '.to_request' do
    let_it_be(:fixtures_folder) { Rails.root.join('fixtures/lib/gitlab/diff/to_merge_request_suggestion') }
    let_it_be(:filepath) { 'cwe-23.rb' }

    let_it_be(:merge_request_diff) { create(:merge_request_diff) }
    let_it_be(:merge_request_diff_file) do
      create(:merge_request_diff_file,
        merge_request_diff: merge_request_diff,
        new_file: false,
        a_mode: 100644,
        b_mode: 100644,
        new_path: filepath,
        old_path: filepath,
        diff: File.read(File.join(fixtures_folder, 'merge_request.diff'))
      )
    end

    let_it_be(:merge_request) do
      create(:merge_request, merge_request_diffs: [merge_request_diff], latest_merge_request_diff: merge_request_diff)
    end

    let_it_be(:diff) { File.read(File.join(fixtures_folder, 'input.diff')) }

    subject(:request) { described_class.new(diff, filepath, merge_request).to_request }

    before do
      merge_request.reload
    end

    context 'when a valid diff is supplied' do
      it 'returns a correctly formatted suggestion request payload' do
        position_payload = {
          position_type: 'text',
          old_path: filepath,
          new_path: filepath,
          base_sha: merge_request.latest_merge_request_diff.base_commit_sha,
          head_sha: merge_request.latest_merge_request_diff.head_commit_sha,
          start_sha: merge_request.latest_merge_request_diff.start_commit_sha,
          old_line: 10,
          new_line: 8,
          ignore_whitespace_change: false
        }

        expect(request[:type]).to eq('DiffNote')
        expect(request[:noteable_type]).to eq(MergeRequest)
        expect(request[:noteable_id]).to eq(merge_request.id)
        expect(request[:position]).to eq(position_payload)
        expect(request[:note]).to eq(File.read(File.join(fixtures_folder, 'suggestion.md')))
      end
    end

    context 'when the filepath does not match the diff' do
      let_it_be(:filepath) { 'cwe-123.rb' }

      it 'raises an error' do
        expect { request }.to raise_error('Unable to parse diff')
      end
    end
  end
end
