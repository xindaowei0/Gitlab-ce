# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::RapidDiffs::MergeRequestPresenter, feature_category: :source_code_management do
  let_it_be(:user) { build_stubbed(:user) }
  let_it_be(:merge_request) { build_stubbed(:merge_request) }
  let(:controller) { instance_double(ApplicationController) }
  let(:view_context) { instance_double(test_view_class) }
  let(:test_view_class) do
    Class.new do
      include Gitlab::Routing.url_helpers

      def params; end
      def cookies; end
      def diff_view; end
    end
  end

  before do
    allow(controller).to receive_messages(
      view_context: view_context,
      current_user: user,
      action_name: 'show'
    )
    allow(view_context).to receive_messages(
      diffs_stats_namespace_project_merge_request_path: '/-/merge_request/diffs_stats',
      diff_files_metadata_namespace_project_merge_request_path: '/-/merge_request/diff_files_metadata',
      diff_file_namespace_project_merge_request_path: '/-/merge_request/diff_file',
      params: {},
      cookies: {},
      diff_view: :inline
    )
  end

  subject(:presenter) { described_class.new(merge_request, controller) }

  describe '#diffs_slice' do
    let(:diff_options) { presenter.send(:diff_options) }
    let(:offset) { presenter.send(:offset) }

    it 'calls first_diffs_slice on the merge_request with the correct arguments' do
      expect(merge_request).to receive(:first_diffs_slice).with(offset, diff_options)

      presenter.diffs_slice
    end
  end

  describe '#diffs_stats_endpoint' do
    subject(:url) { presenter.diffs_stats_endpoint }

    it { is_expected.to eq('/-/merge_request/diffs_stats') }
  end

  describe '#diff_files_endpoint' do
    subject(:url) { presenter.diff_files_endpoint }

    it { is_expected.to eq('/-/merge_request/diff_files_metadata') }
  end

  describe '#diff_file_endpoint' do
    subject(:url) { presenter.diff_file_endpoint }

    it { is_expected.to eq('/-/merge_request/diff_file') }
  end

  describe 'stream urls' do
    before do
      allow(merge_request).to receive_message_chain(:diffs_for_streaming, :diff_files, :count).and_return(20)
      allow(view_context).to receive(:diffs_stream_namespace_project_merge_request_path)
                               .and_return('/-/merge_request/diffs_stream')
      allow(view_context).to receive(:diffs_stream_namespace_project_merge_request_path)
                               .with(offset: 5, view: :inline)
                               .and_return('/-/merge_request/diffs_stream?offset=5&view=inline')
    end

    describe '#diffs_stream_url' do
      subject(:url) { presenter.diffs_stream_url }

      it { is_expected.to eq('/-/merge_request/diffs_stream?offset=5&view=inline') }
    end

    describe '#reload_stream_url' do
      subject(:url) { presenter.reload_stream_url }

      it { is_expected.to eq('/-/merge_request/diffs_stream') }
    end
  end

  describe '#lazy?' do
    subject(:method) { presenter.lazy? }

    it { is_expected.to be(false) }
  end

  describe '#should_sort_metadata_files?' do
    subject(:method) { presenter.should_sort_metadata_files? }

    it { is_expected.to be(true) }
  end
end
