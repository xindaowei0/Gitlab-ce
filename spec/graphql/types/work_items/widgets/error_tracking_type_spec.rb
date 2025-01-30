# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::WorkItems::Widgets::ErrorTrackingType, feature_category: :team_planning do
  it 'exposes the expected fields' do
    expected_fields = %i[type issue_id issue_stack_trace_path integrated_error_tracking_enabled]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end
end
