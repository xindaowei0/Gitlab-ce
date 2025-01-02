# frozen_string_literal: true

require 'rubocop_spec_helper'

require_relative '../../../../rubocop/cop/rspec/before_all_stub_feature_flags'

RSpec.describe Rubocop::Cop::RSpec::BeforeAllStubFeatureFlags, feature_category: :tooling do
  context 'when using stub_feature_flags in before_all' do
    let(:source) do
      <<~SRC
        before_all do
        ^^^^^^^^^^ Use `before` when used with `stub_feature_flags`.
          stub_feature_flags(feature_flag: false)
        end
      SRC
    end

    it 'registers an offense', :aggregate_failures do
      expect_offense(source)
    end
  end

  context 'when using stub_feature_flags in before' do
    let(:source) do
      <<~SRC
        before do
          stub_feature_flags(feature_flag: false)
        end
      SRC
    end

    it 'does not register an offense' do
      expect_no_offenses(source)
    end
  end
end
