# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::WorkItems::Widgets::StartAndDueDateType do
  it 'exposes the expected fields' do
    expected_fields = %i[due_date start_date type]
    if Gitlab.ee?
      expected_fields += %i[
        due_date_fixed
        due_date_is_fixed
        due_date_sourcing_work_item
        due_date_sourcing_milestone
        start_date_fixed
        start_date_is_fixed
        start_date_sourcing_work_item
        start_date_sourcing_milestone
      ]
    end

    expect(described_class).to have_graphql_fields(*expected_fields)
  end
end
