# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::UsageDataCounters::WikiPageCounter, :clean_gitlab_redis_shared_state do
  shared_examples :wiki_page_event do |event|
    increment = "page_#{event}!".to_sym
    read = "total_#{event}".to_sym

    describe ".#{increment}" do
      it "increments the wiki page #{event} counter by 1" do
        expect do
          described_class.send(increment)
        end.to change { described_class.send(read) }.by 1
      end
    end

    describe ".#{read}" do
      let(:event_count) { 5 }

      it "returns the total amount of times we have called #{increment}" do
        event_count.times do
          described_class.send(increment)
        end

        expect(described_class.send(read)).to eq(event_count)
      end
    end
  end

  include_examples :wiki_page_event, :created
  include_examples :wiki_page_event, :edited

  describe 'unknown events' do
    it 'cannot increment' do
      expect { described_class.page_wibbled! }.to raise_error NoMethodError
    end

    it 'cannot read' do
      expect { described_class.total_wibbled }.to raise_error NoMethodError
    end
  end
end
