# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::WorkItems::WidgetDefinitions::StartAndDueDateType, feature_category: :team_planning do
  it { expect(described_class.graphql_name).to eq('WorkItemWidgetDefinitionStartAndDueDate') }

  it 'exposes the expected fields' do
    expected_fields = %w[type can_roll_up]

    expected_fields.each do |field|
      expect(described_class).to have_graphql_field(field)
    end
  end
end
