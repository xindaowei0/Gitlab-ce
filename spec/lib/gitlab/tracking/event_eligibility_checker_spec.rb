# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Tracking::EventEligibilityChecker, feature_category: :service_ping do
  using RSpec::Parameterized::TableSyntax

  describe '#eligible?' do
    let(:checker) { described_class.new }

    subject { checker.eligible?(event_name) }

    where(:event_name, :product_usage_data_enabled, :dot_com, :result) do
      'perform_completion_worker' | true  | false | true
      'perform_completion_worker' | false | false | true
      'some_other_event'          | true  | false | true
      'some_other_event'          | false | false | false
      'some_other_event'          | false | true | true
    end

    before do
      allow(Gitlab).to receive(:com?).and_return(dot_com)
      allow(Gitlab::CurrentSettings).to receive(:product_usage_data_enabled?).and_return(product_usage_data_enabled)
    end

    with_them do
      it { is_expected.to eq(result) }
    end
  end
end
