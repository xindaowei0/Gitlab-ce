# frozen_string_literal: true

require 'fast_spec_helper'

require_relative '../../../../lib/authn/token_field/generator/routable_token'
require_relative '../../../../lib/authn/token_field/decoders/v1/routable_payload'
require_relative '../../../../lib/ci/runners/token_partition'

RSpec.describe Ci::Runners::TokenPartition, feature_category: :continuous_integration do
  describe '.from' do
    subject(:partition_key) { described_class.from(token) }

    let(:token) { "glrtr-W5m1cHR6skC98Bx7XkuYjmM6MQpnOjgKbzpyegp0OjIQ.01.181uebm4k" }

    it { is_expected.to eq('group_type') }

    context 'with invalid token' do
      let(:token) { "glrtr-W5m1cHR6skC98Bx7XkuYjmM6MQpnOjgKbzpyegp0OjIQ.01.181uebm4l" }

      it { is_expected.to be_nil }
    end
  end
end
