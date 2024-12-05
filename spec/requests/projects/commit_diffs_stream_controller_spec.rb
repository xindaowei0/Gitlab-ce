# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Commit diffs stream', feature_category: :source_code_management do
  let_it_be(:project) { create(:project, :public, :repository) }
  let_it_be(:user) { create(:user, maintainer_of: project) }
  let(:commit_with_two_diffs) { project.commit("874797c3a73b60d2187ed6e2fcabd289ff75171e") }
  let(:offset) { 0 }
  let(:diff_files) { commit_with_two_diffs.diffs.diff_files }

  before do
    sign_in(user)
  end

  describe 'GET diffs_stream' do
    def send_request(**extra_params)
      params = {
        namespace_id: project.namespace,
        project_id: project,
        id: commit_with_two_diffs.id,
        offset: offset
      }

      get diffs_stream_namespace_project_commit_path(params.merge(extra_params))
    end

    it 'includes all diffs' do
      send_request

      streamed_content = response.body

      commit_with_two_diffs.diffs.diff_files.each do |diff_file|
        expect(streamed_content).to include(diff_file.new_path)
      end
    end

    include_examples 'diffs stream tests'

    context 'with diffs_blob option' do
      context 'when offset is not given' do
        it 'streams all diffs' do
          send_request(diff_blobs: true)

          expect(response).to have_gitlab_http_status(:success)
          expect(response.body).to include(*file_identifier_hashes(merge_request.merge_request_diff))
        end
      end

      context 'when offset is given' do
        let(:offset) { 1 }

        it 'streams diffs except the offset' do
          send_request(diff_blobs: true, offset: offset)

          diff_files = commit_with_two_diffs.diffs.diff_files.to_a
          offset_file_identifier_hashes = diff_files.take(offset).map(&:file_identifier_hash)
          remaining_file_identifier_hashes = diff_files.slice(offset..).map(&:file_identifier_hash)

          expect(response).to have_gitlab_http_status(:success)
          expect(response.body).not_to include(*offset_file_identifier_hashes)
          expect(response.body).to include(*remaining_file_identifier_hashes)
        end
      end
    end
  end
end
