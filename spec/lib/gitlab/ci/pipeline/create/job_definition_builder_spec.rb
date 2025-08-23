# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Pipeline::Create::JobDefinitionBuilder, feature_category: :pipeline_composition do
  include Ci::PartitioningHelpers

  let_it_be(:project) { create(:project) }

  let(:pipeline) { build(:ci_empty_pipeline, project: project, partition_id: ci_testing_partition_id) }
  let(:builds) { [] }

  subject(:builder) { described_class.new(pipeline, builds) }

  before do
    stub_current_partition_id(ci_testing_partition_id)
  end

  describe '#run' do
    context 'with no builds' do
      it 'does not create any job definitions' do
        expect { builder.run }.not_to change { Ci::JobDefinition.count }
      end
    end

    context 'with builds having temp_job_definition_attrs' do
      let(:job1) { build_with_attributes(name: 'job1', options: { script: ['echo test'] }) }
      let(:job2) { build_with_attributes(name: 'job2', options: { script: ['echo test'] }) }
      let(:job3) { build_with_attributes(name: 'job3', options: { script: ['echo different'] }) }

      before do
        builds.push(job1, job2, job3)
      end

      it 'creates unique job definitions' do
        expect { builder.run }.to change { Ci::JobDefinition.count }.by(2)
      end

      it 'builds job definition instances for each build' do
        builder.run

        expect(job1.job_definition_instance).to be_present
        expect(job2.job_definition_instance).to be_present
        expect(job3.job_definition_instance).to be_present

        # The instances are built but not persisted yet
        expect(job1.job_definition_instance).not_to be_persisted
      end

      it 'deduplicates job definitions with same checksum' do
        builder.run

        # job1 and job2 should share the same job definition
        expect(job1.job_definition_instance.job_definition).to eq(job2.job_definition_instance.job_definition)
        expect(job3.job_definition_instance.job_definition).not_to eq(job1.job_definition_instance.job_definition)
      end

      it 'sets correct attributes on job definitions' do
        builder.run

        job_def1 = job1.job_definition_instance.job_definition
        expect(job_def1.project).to eq(project)
        expect(job_def1.partition_id).to eq(pipeline.partition_id)
        expect(job_def1.config[:options]).to eq(script: ['echo test'])

        job_def3 = job3.job_definition_instance.job_definition
        expect(job_def3.config[:options]).to eq(script: ['echo different'])
      end

      it 'sets correct attributes on job definition instances' do
        builder.run

        instance = job1.job_definition_instance
        expect(instance.partition_id).to eq(pipeline.partition_id)
        expect(instance.project).to eq(project)
        expect(instance.job_definition).to be_present
      end
    end

    context 'with existing job definitions' do
      let(:job1) { build_with_attributes(name: 'job1', options: { script: ['echo test'] }) }
      let(:job2) { build_with_attributes(name: 'job2', options: { script: ['echo test'] }) }

      let!(:existing_job_definition) do
        config = Ci::JobDefinition.sanitize_and_checksum(options: { script: ['echo test'] })
        create(:ci_job_definition,
          project: project,
          partition_id: pipeline.partition_id,
          checksum: config[:checksum],
          config: config.except(:checksum)
        )
      end

      before do
        builds.push(job1, job2)
      end

      it 'reuses existing job definition' do
        expect { builder.run }.not_to change { Ci::JobDefinition.count }
      end

      it 'creates job definition instances pointing to existing definition' do
        builder.run

        expect(job1.job_definition_instance.job_definition).to eq(existing_job_definition)
        expect(job2.job_definition_instance.job_definition).to eq(existing_job_definition)
      end
    end

    context 'when write_to_new_ci_destinations feature flag is disabled' do
      before do
        stub_feature_flags(write_to_new_ci_destinations: false)
      end

      it 'does not create job definitions' do
        build = build_with_attributes(options: { script: ['echo test'] })
        builds << build

        expect { builder.run }.not_to change { Ci::JobDefinition.count }
      end

      it 'does not create job definition instances' do
        build = build_with_attributes(options: { script: ['echo test'] })
        builds << build

        expect { builder.run }.not_to change { Ci::JobDefinitionInstance.count }
      end
    end
  end

  private

  def build_with_attributes(name: 'test_job', **config_attrs)
    build(:ci_build, pipeline: pipeline, project: project, name: name).tap do |job|
      job.temp_job_definition_attrs = Ci::JobDefinition.sanitize_and_checksum(config_attrs)
    end
  end
end
