# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Usage::Metrics::Instrumentations::CountCiRunnerManagerExecutorTypesMetric,
  feature_category: :service_ping do
  let_it_be(:docker_executor) { create(:ci_runner_machine, executor_type: :docker) }
  let_it_be(:custom_executor) { create_list(:ci_runner_machine, 2, executor_type: :custom) }
  let(:expected_value) { { 'docker' => 1, 'custom' => 2 } }

  it_behaves_like 'a correct instrumented metric value', { time_frame: 'all', data_source: 'database' }
end
