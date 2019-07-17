# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::UsageDataCounters::WikiPageCounter, :clean_gitlab_redis_shared_state do
  describe '.page_created!' do
    it 'increments the wiki page creation counter by 1' do
      expect do
        described_class.page_created!
      end.to change { described_class.total_created }.by 1
    end
  end

  describe '.total_created' do
    let(:event_count) { 5 }

    it 'returns the total amount of times we have called page_created!' do
      event_count.times do
        described_class.page_created!
      end

      expect(described_class.total_created).to eq(event_count)
    end
  end
end
