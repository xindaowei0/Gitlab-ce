# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Snippets::DetermineTypeFromParams, feature_category: :source_code_management do
  subject(:result) { described_class.new(params: params).execute }

  describe 'execute' do
    let_it_be(:project) { build(:project) }

    let(:params) { { project: project } }

    context 'when a project is provided' do
      it 'returns the type of Snippet' do
        expect(result).to eq(Snippet)
      end
    end

    context 'when a project is not provided' do
      let(:params) { {} }

      it 'returns the type of PersonalSnippet' do
        expect(result).to eq(PersonalSnippet)
      end
    end
  end
end
