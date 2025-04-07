# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::Workloads::SimplifiedWorkloadBuilderService, feature_category: :continuous_integration do

  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, :repository, group: group) }
  let_it_be(:user) { create(:user, maintainer_of: project) }
  let_it_be(:image) { 'test_docker_image' }
  let_it_be(:source) { :duo_workflow }
  let_it_be(:commands) { ['echo hello world'] }
  let_it_be(:variables) { { 'MY_ENV_VAR' => 'my env var value' } }

  subject(:builder) do
    described_class.new(project: project, current_user: user)
  end

  before do
    builder.image = image
    builder.commands = commands
    builder.variables = variables
  end

  it 'builds a workload' do
    workload = builder.build

    expect(workload.job).to eq({
      image: image,
      variables: {
        "MY_ENV_VAR" => {
          value: "my env var value",
          expand: false
        }
      },
      script: commands,
      timeout: "7200 seconds",
    })
  end

  it 'builds a workload that can be run by RunWorkloadService' do
    workload = builder.build

    run_service = Ci::Workloads::RunWorkloadService
      .new(project: project, current_user: user, source: source, workload: workload)

    result = run_service.execute
    expect(result).to be_success
    expect(result.payload).to be_a(Ci::Pipeline)
    expect(result.payload.full_error_messages).to eq('')
  end

  it 'allows setting artifacts_paths' do
    builder.artifacts_paths = ['my-artifact-path']
    workload = builder.build

    expect(workload.job[:artifacts]).to eq({
      paths: ['my-artifact-path'],
    })
  end
end
