# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Snippets::PersonalSnippets::BuildService, feature_category: :source_code_management do
  describe '#execute' do
    let_it_be(:user) { create(:user) }
    let(:snippet) { subject.payload[:snippet] }
    let_it_be(:admin) { create(:user, :admin) }

    let(:action) { :create }
    let(:params) do
      {
        title: 'Test snippet',
        file_name: 'snippet.rb',
        content: 'puts "hello world"',
        visibility_level: Gitlab::VisibilityLevel::PRIVATE
      }
    end

    let(:creator) { admin }

    subject { described_class.new(params: params).execute }

    it 'builds a PersonalSnippet from the params' do
      expect(snippet.title).to eq(params[:title])
      expect(snippet.file_name).to eq(params[:file_name])
      expect(snippet.content).to eq(params[:content])
      expect(snippet.visibility_level).to eq(params[:visibility_level])
    end

    context 'when snippet_actions param is present' do
      let(:file_path) { 'snippet_file_path.rb' }
      let(:content) { 'snippet_content' }
      let(:snippet_actions) { [{ action: 'create', file_path: file_path, content: content }] }
      let(:params) do
        {
          title: 'Test snippet',
          visibility_level: Gitlab::VisibilityLevel::PRIVATE,
          snippet_actions: snippet_actions
        }
      end

      it 'builds a snippet with the snippet action related attributes' do
        expect(snippet.title).to eq(params[:title])
        expect(snippet.visibility_level).to eq(params[:visibility_level])
        expect(snippet.file_name).to eq(file_path)
        expect(snippet.content).to eq(content)
      end
    end

    xcontext 'when a current organization id is present' do
      it 'uses that id in the build'
    end

    xcontext 'when a current organization id is no present' do
      it 'uses the default organization id in the build'
    end
  end
end
