# frozen_string_literal: true

require "spec_helper"

require_relative './shared'

RSpec.describe RapidDiffs::CompareRevisionsDiffFileComponent, feature_category: :code_review_workflow do
  include_context "with diff file component tests"

  let(:content_sha) { 'abc123def456' }

  before do
    allow(diff_file).to receive(:repository).and_return(repository)
    allow(repository).to receive(:commit).with(RepoHelpers.sample_commit.id).and_return(sample_commit)
    allow(diff_file).to receive_messages(
      new_path: 'path/to/file.rb',
      old_path: 'old/path/to/file.rb',
      content_sha: content_sha,
      repository: repository,
      diffable_text?: true
    )
  end

  describe 'header menu options' do
    context 'with text diff file' do
      before do
        allow(diff_file).to receive_messages(
          text?: true
        )
      end

      it 'renders additional options' do
        render_component

        options_menu_items = Gitlab::Json.parse(page.find('script', visible: false).text)

        expect(options_menu_items[0]['text']).to eq("View file @ #{content_sha[0..7]}")
      end
    end

    context 'when content_sha is nil' do
      let(:content_sha) { nil }

      it 'does not include view file menu item in additional_menu_items' do
        component = described_class.new(diff_file: diff_file)

        expect(component.additional_menu_items).to be_empty
      end
    end
  end

  def render_component(**args)
    render_inline(described_class.new(diff_file:, **args))
  end
end
