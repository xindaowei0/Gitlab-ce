# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::UsageDataCounters::WebIdeCounter, :clean_gitlab_redis_shared_state do
  describe '.increment_commits_count' do
    it 'increments the web ide commits counter by 1' do
      expect do
        described_class.increment_commits_count
      end.to change { described_class.total_commits_count }.from(0).to(1)
    end
  end

  describe '.total_commits_count' do
    it 'returns the total amount of web ide commits' do
      described_class.increment_commits_count
      described_class.increment_commits_count

      expect(described_class.total_commits_count).to eq(2)
    end
  end

  describe '.increment_merge_requests_count' do
    it 'increments the web ide merge requests counter by 1' do
      expect do
        described_class.increment_merge_requests_count
      end.to change { described_class.total_merge_requests_count }.from(0).to(1)
    end
  end

  describe '.total_merge_requests_count' do
    it 'returns the total amount of web ide merge requests' do
      described_class.increment_merge_requests_count
      described_class.increment_merge_requests_count

      expect(described_class.total_merge_requests_count).to eq(2)
    end
  end

  describe '.increment_views_count' do
    it 'increments the web ide views counter by 1' do
      expect do
        described_class.increment_views_count
      end.to change { described_class.total_views_count }.from(0).to(1)
    end
  end

  describe '.total_views_count' do
    it 'returns the total amount of web ide views' do
      described_class.increment_views_count
      described_class.increment_views_count

      expect(described_class.total_views_count).to eq(2)
    end
  end
end
