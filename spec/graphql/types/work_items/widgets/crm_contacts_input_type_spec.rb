# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Types::WorkItems::Widgets::CrmContactsInputType, feature_category: :service_desk do
  it { expect(described_class.graphql_name).to eq('WorkItemWidgetCrmContactsInput') }

  it { expect(described_class.arguments.keys).to match_array(%w[contactIds operationMode]) }
end
