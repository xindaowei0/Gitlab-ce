# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RapidDiffs::BasePresenter, feature_category: :source_code_management do
  subject(:presenter) { described_class.new(Class.new, :inline, {}) }

  describe '#initialize' do
    context 'when environment is provided' do
      let(:environment) { build(:environment) }
      let(:presenter_with_env) { described_class.new(Class.new, :inline, {}, nil, environment) }

      it 'sets the environment' do
        expect(presenter_with_env.environment).to eq(environment)
      end
    end

    context 'when environment is not provided' do
      it 'sets environment to nil' do
        expect(presenter.environment).to be_nil
      end
    end

    context 'when environment is explicitly nil' do
      let(:presenter_with_nil_env) { described_class.new(Class.new, :inline, {}, nil, nil) }

      it 'sets environment to nil' do
        expect(presenter_with_nil_env.environment).to be_nil
      end
    end
  end

  describe '#environment' do
    context 'when environment is set' do
      let(:environment) { build(:environment) }
      let(:presenter_with_env) { described_class.new(Class.new, :inline, {}, nil, environment) }

      it 'returns the environment' do
        expect(presenter_with_env.environment).to eq(environment)
      end
    end

    context 'when environment is not set' do
      it 'returns nil' do
        expect(presenter.environment).to be_nil
      end
    end
  end

  describe 'abstract methods' do
    it 'raises a NotImplementedError for #diffs_stats_endpoint' do
      expect { presenter.diffs_stats_endpoint }.to raise_error(NotImplementedError)
    end

    it 'raises a NotImplementedError for #diff_files_endpoint' do
      expect { presenter.diff_files_endpoint }.to raise_error(NotImplementedError)
    end

    it 'raises a NotImplementedError for #diff_file_endpoint' do
      expect { presenter.diff_file_endpoint }.to raise_error(NotImplementedError)
    end

    it 'raises a NotImplementedError for #reload_stream_url' do
      expect { presenter.send(:reload_stream_url) }.to raise_error(NotImplementedError)
    end
  end
end
