# frozen_string_literal: true

require 'fast_spec_helper'

describe Gitlab::Tracing::Graphql do
  describe "#measure" do
    context "when enabled" do
      let(:span) { OpenTracing.start_span('test', ignore_active_scope: true) }
      subject { described_class.new }

      it 'yields with measurement' do
        input_tags = { platform_key: 'pkey', key: 'key' }
        expected_tags = {
          'component' => 'web',
          'span.kind' => 'server',
          'platform_key' => 'pkey',
          'key' => 'key'
        }

        expect(subject)
          .to receive(:in_tracing_span)
          .with(operation_name: "pkey.key", tags: expected_tags)
          .and_yield(span)

        expect { |b| subject.measure(tags: input_tags, &b) }.to yield_control
      end
    end

    context "when disabled" do
      subject { described_class.new(enabled: false) }

      it 'yields without measurement' do
        expect(subject).not_to receive(:in_tracing_span)

        expect { |b| subject.measure(tags: {}, &b) }.to yield_control
      end
    end
  end
end
