# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Compare diffs stream', feature_category: :source_code_management do
  let_it_be(:project) { create(:project, :public, :repository) }
  let_it_be(:user) { create(:user, maintainer_of: project) }

  let(:whitespace) { nil }
  let(:straight) { true }
  let(:page) { nil }
  let(:from_project_id) { nil }
  let(:offset) { 0 }
  let(:start_ref) { '08f22f25' }
  let(:target_ref) { 'master' }

  let(:request_params) do
    {
      namespace_id: project.namespace,
      project_id: project,
      from_project_id: from_project_id,
      from: start_ref,
      to: target_ref,
      w: whitespace,
      page: page,
      straight: straight,
      offset: offset
    }
  end

  let(:raw_compare) do
    project.repository.compare_source_branch(target_ref, project.repository, start_ref, straight: straight)
  end

  let(:compare) { Compare.new(raw_compare, project, base_sha: nil, straight: straight) }
  let(:diff_files) { compare.diffs.diff_files.to_a }

  describe 'GET diffs_stream' do
    def go(**extra_params)
      get diffs_stream_namespace_project_compare_index_path(request_params.merge(extra_params))
    end

    it 'includes all diffs' do
      go

      streamed_content = response.body

      diff_files.each do |diff_file|
        expect(streamed_content).to include(diff_file.old_path)
      end
    end

    context 'with diffs_blob option' do
      context 'when offset is not given' do
        it 'streams all diffs' do
          go(diff_blobs: true)

          expect(response).to have_gitlab_http_status(:success)
          expect(response.body).to include(*diff_files.to_a.map(&:old_path))
        end
      end

      context 'when offset is given' do
        let(:offset) { 1 }

        it 'streams diffs except the offset' do
          go(diff_blobs: true, offset: offset)

          offset_old_content_sha_hashes = diff_files.take(offset).map(&:old_path)
          remaining_old_content_sha_hashes = diff_files.slice(offset..).map(&:old_path)

          expect(response).to have_gitlab_http_status(:success)
          expect(response.body).not_to include(*offset_old_content_sha_hashes)
          expect(response.body).to include(*remaining_old_content_sha_hashes)
        end
      end
    end

    include_examples 'diffs stream tests'
  end
end
