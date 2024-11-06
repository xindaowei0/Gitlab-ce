# frozen_string_literal: true

require 'rubocop_spec_helper'
require 'rspec-parameterized'
require_relative '../../../../rubocop/cop/rspec/tracking_matchers'

RSpec.describe RuboCop::Cop::RSpec::TrackingMatchers, feature_category: :shared do
  let(:source_file) { 'spec/features/foo_spec.rb' }

  describe 'good examples' do
    where(:code) do
      [
        "have_tracking(testid: 'testid', action: 'action')",
        "have_internal_tracking(testid: 'testid', event: 'event')",
        "have_css('[data-foo=\"foo\"]')"
      ]
    end

    with_them do
      it 'does not register an offense' do
        expect_no_offenses(code)
      end
    end
  end

  describe 'bad examples' do
    where(:code) do
      [
        "have_css('[data-track-action=\"some-action\"]')",
        "have_css('[data-track-label=\"some-label\"]')",
        "have_css('[data-track-property=\"some-property\"]')",
        "have_selector('[data-track-action=\"some-action\"]')",
        "have_selector('[data-track-label=\"some-label\"]')",
        "have_selector('[data-track-property=\"some-property\"]')",
        "have_css('[data-event-tracking=\"some-action\"]')",
        "have_css('[data-event-label=\"some-label\"]')",
        "have_selector('[data-event-tracking=\"some-action\"]')",
        "have_selector('[data-event-label=\"some-label\"]')",
      ]
    end

    with_them do
      it 'does not register an offense' do
        expect_offense(<<~CODE, node: code)
          %{node}
          ^{node} Prefer to use custom matcher blah[...]
        CODE
      end
    end
  end
end
