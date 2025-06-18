# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::RapidDiffs::ComparePresenter, feature_category: :source_code_management do
  let_it_be(:user) { build_stubbed(:user) }
  let_it_be(:compare) { build_stubbed(:compare) }
  let(:controller) { instance_double(Projects::CompareController) }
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
      action_name: 'show',
      compare_params: {}
    )
    allow(view_context).to receive_messages(
      diffs_stats_namespace_project_compare_index_path: '/-/compare/diffs_stats',
      diff_files_metadata_namespace_project_compare_index_path: '/-/compare/diff_files_metadata',
      diff_file_namespace_project_compare_index_path: '/-/compare/diff_file',
      params: {},
      cookies: {},
      diff_view: :inline
    )
  end

  subject(:presenter) { described_class.new(compare, controller) }

  describe '#diffs_slice' do
    subject(:diffs_slice) { presenter.diffs_slice }

    it { is_expected.to be_nil }
  end

  describe '#diffs_stats_endpoint' do
    subject(:url) { presenter.diffs_stats_endpoint }

    it { is_expected.to eq('/-/compare/diffs_stats') }
  end

  describe '#diff_files_endpoint' do
    subject(:url) { presenter.diff_files_endpoint }

    it { is_expected.to eq('/-/compare/diff_files_metadata') }
  end

  describe '#diff_file_endpoint' do
    subject(:url) { presenter.diff_file_endpoint }

    it { is_expected.to eq('/-/compare/diff_file') }
  end

  describe 'stream urls' do
    before do
      allow(view_context).to receive(:diffs_stream_namespace_project_compare_index_path)
                               .and_return('/-/compare/diffs_stream')
    end

    describe '#diffs_stream_url' do
      subject(:url) { presenter.diffs_stream_url }

      it { is_expected.to be_nil }
    end

    describe '#reload_stream_url' do
      subject(:url) { presenter.reload_stream_url }

      it { is_expected.to eq('/-/compare/diffs_stream') }
    end
  end

  describe '#lazy?' do
    subject(:method) { presenter.lazy? }

    it { is_expected.to be(true) }
  end

  describe '#should_sort_metadata_files?' do
    subject(:method) { presenter.should_sort_metadata_files? }

    it { is_expected.to be(false) }
  end
end
