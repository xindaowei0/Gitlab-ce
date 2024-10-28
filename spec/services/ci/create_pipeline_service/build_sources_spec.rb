# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CreatePipelineService, feature_category: :security_policy_management do # rubocop:disable RSpec/SpecFilePathFormat -- path is correct
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, :repository, group: group) }
  let_it_be_with_reload(:compliance_project) { create(:project, :empty_repo, group: group) }
  let_it_be(:user) { create(:user, developer_of: [project, compliance_project]) }

  let(:ref_name) { 'refs/heads/master' }
  let(:opts) { {} }

  let(:service) { described_class.new(project, user, { ref: ref_name }) }

  subject(:execute) do
    service.execute(:push, **opts)
  end

  describe '#execute' do
    let(:config) do
      {
        production: { stage: 'deploy', script: 'cap prod' },
        rspec: { stage: 'test', script: 'rspec' },
        spinach: { stage: 'test', script: 'spinach' }
      }
    end

    before do
      stub_ci_pipeline_yaml_file(YAML.dump(config))
    end

    context 'without security policy' do
      it 'sets only the pipeline source' do
        pipeline = execute.payload

        pipeline.builds.each do |build|
          expect(build.build_source.project_id).to eq(project.id)
          expect(build.build_source.source).to be_nil
          expect(build.build_source.pipeline_source).to eq('push')
        end
      end
    end
  end
end
