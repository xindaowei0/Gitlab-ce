# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Usage::Metrics::Instrumentations::IntegrationsProjectsActiveMetric,
  feature_category: :integrations do
  let(:options) { { type: 'pivotaltracker' } }
  let(:expected_value) { 3 }
  let(:expected_query) do
    "SELECT COUNT(\"integrations\".\"id\") FROM \"integrations\" " \
      "WHERE \"integrations\".\"active\" = TRUE AND \"integrations\".\"project_id\" IS NOT NULL " \
      "AND \"integrations\".\"type_new\" = 'Integrations::Pivotaltracker'"
  end

  before do
    create :harbor_integration
    create_list :pivotaltracker_integration, 3

    create :pivotaltracker_integration, project: nil, group: create(:group)
  end

  it_behaves_like 'a correct instrumented metric value and query',
    { options: { type: 'pivotaltracker' }, time_frame: 'all' }

  it "raises an exception if option is not present" do
    expect do
      described_class.new(options: options.except(:type), time_frame: 'all')
    end.to raise_error(ArgumentError, %r{type  must be one of})
  end

  it "raises an exception if option has invalid value" do
    expect do
      options[:type] = 'blahblah'
      described_class.new(options: options, time_frame: 'all')
    end.to raise_error(ArgumentError, %r{type blahblah must be one of})
  end
end
