# frozen_string_literal: true

require 'spec_helper'
require './keeps/helpers/roulette'

RSpec.describe Keeps::Helpers::Roulette, feature_category: :tooling do
  let_it_be(:stats) { fixture_file('keeps/helpers/stats.json') }
  let(:roulette) { described_class.new }

  context 'when reviewers are available' do
    before do
      stub_request(:get, described_class::STATS_JSON_URL).to_return(status: 200, body: stats)
    end

    subject(:reviewer) { roulette.random_reviewer_for('maintainer::backend') }

    it 'returns the available reviewer for the role' do
      expect(reviewer).to eq('tiera')
    end
  end

  context 'when reviewers are unavailable' do
    before do
      stub_request(:get, described_class::STATS_JSON_URL).to_return(status: 200, body: stats)
      allow(roulette).to receive(:status_available?).at_least(:once).and_return(false)
    end

    subject(:reviewer) { roulette.random_reviewer_for('maintainer::backend') }

    it 'returns the available reviewer for the role' do
      expect(reviewer).to be_nil
    end
  end

  context 'when get request raises an error' do
    let_it_be(:error_code) { 404 }
    let_it_be(:error_message) { { message: 'not found' }.to_json }

    before do
      stub_request(:get, described_class::STATS_JSON_URL).to_return(status: error_code, body: error_message)
    end

    subject(:reviewer) { roulette.random_reviewer_for('maintainer::backend') }

    it 'raises an error' do
      message = "Failed to get roulette stats with response code: #{error_code} and body:\n#{error_message}"
      expect { reviewer }.to raise_error(Keeps::Helpers::Roulette::Error, message)
    end
  end
end
