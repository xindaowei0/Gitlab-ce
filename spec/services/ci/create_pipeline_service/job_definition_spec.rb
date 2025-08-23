# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CreatePipelineService, feature_category: :pipeline_composition do
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:user)    { project.first_owner }

  let(:service)  { described_class.new(project, user, { ref: 'master' }) }
  let(:pipeline) { service.execute(:push, content: config).payload }

  context 'when there are different parallle jobs' do
    let(:config) do
      <<-YAML
      rspec1:
        script: rspec 1
        parallel: 2

      rspec2:
        script: rspec 2

      lint1:
        script: lint 1
        variables:
          ABC: XYZ
        parallel: 2

      lint2:
        script: lint 2
        interruptible: true

      with_id_tokens:
        script: hello 1
        id_tokens:
          TEST_ID_TOKEN:
            aud: 'https://gitlab.com'

      with_secrets:
        script: hello 2
        secrets:
          TEST_SECRET:
            gitlab_secrets_manager:
              name: foo
      YAML
    end

    let(:rspec11)        { find_job('rspec1 1/2') }
    let(:rspec12)        { find_job('rspec1 2/2') }
    let(:rspec2)         { find_job('rspec2') }
    let(:lint11)         { find_job('lint1 1/2') }
    let(:lint12)         { find_job('lint1 2/2') }
    let(:lint2)          { find_job('lint2') }
    let(:with_id_tokens) { find_job('with_id_tokens') }
    let(:with_secrets)   { find_job('with_secrets') }

    it 'creates job definition for each unique job' do
      expect do
        expect(pipeline).to be_created_successfully
      end.to change { ::Ci::JobDefinition.count }.by(8)
         .and change { ::Ci::JobDefinitionInstance.count }.by(8)

      expect(rspec11.job_definition.config[:options][:script]).to eq(['rspec 1'])
      expect(rspec2.job_definition.config[:options][:script]).to eq(['rspec 2'])
      expect(lint11.job_definition.config[:options][:script]).to eq(['lint 1'])
      expect(lint2.job_definition.config[:options][:script]).to eq(['lint 2'])
      expect(with_id_tokens.job_definition.config[:options][:script]).to eq(['hello 1'])
      expect(with_secrets.job_definition.config[:options][:script]).to eq(['hello 2'])
    end

    it 'avoids creating duplicate job definitions' do
      # creating the first pipeline
      service.execute(:push, content: config).payload

      # creating the second pipeline
      expect do
        expect do
          expect(pipeline).to be_created_successfully
        end.not_to change { ::Ci::JobDefinition.count }
      end.to change { ::Ci::JobDefinitionInstance.count }.by(8)
    end
  end

  describe 'on race conditions' do
    let(:config) do
      <<-YAML
      shared_job:
        script: echo "shared config"
        variables:
          SHARED: "value"
      YAML
    end

    around do |example|
      Sidekiq::Worker.skipping_transaction_check { example.run }
    end

    it 'handles concurrent pipeline creation with identical jobs' do
      concurrency_level = 4
      created_pipelines = []
      exceptions_occurred = []

      with_threads(count: concurrency_level) do
        service = described_class.new(project, user, { ref: 'master' })
        pipeline = service.execute(:push, content: config).payload

        created_pipelines << pipeline if pipeline.persisted?
      rescue StandardError => e
        exceptions_occurred << e
      end

      expect(exceptions_occurred).to be_empty

      expect(created_pipelines.size).to eq(concurrency_level)
      expect(created_pipelines).to all(be_persisted)

      expect(::Ci::JobDefinitionInstance.count).to eq(concurrency_level)

      job_definitions = created_pipelines.flat_map(&:processables).filter_map(&:job_definition)
      expect(job_definitions.map(&:id).uniq.size).to eq(1)
    end

    it 'creates separate JobDefinitions for different configurations' do
      concurrency_level = 3
      created_pipelines = []
      exceptions_occurred = []

      ci_configs = Array.new(concurrency_level) do |i|
        <<-YAML
        job_#{i}:
          script: echo "job #{i}"
        YAML
      end

      with_threads(count: concurrency_level) do |i|
        service = described_class.new(project, user, { ref: 'master' })
        pipeline = service.execute(:push, content: ci_configs[i]).payload

        created_pipelines << pipeline if pipeline.persisted?
      rescue StandardError => e
        exceptions_occurred << e
      end

      expect(exceptions_occurred).to be_empty

      expect(created_pipelines.size).to eq(concurrency_level)

      expect(::Ci::JobDefinition.count).to eq(concurrency_level)
      expect(::Ci::JobDefinitionInstance.count).to eq(concurrency_level)
    end
  end

  private

  def find_job(name)
    pipeline.processables.find { |job| job.name == name }
  end

  def with_threads(count: 5, &block)
    return unless block

    # create a race condition - structure from https://blog.arkency.com/2015/09/testing-race-conditions/
    wait_for_it = true

    threads = Array.new(count) do |i|
      Thread.new do
        # each thread must checkout its own connection
        ApplicationRecord.connection_pool.with_connection do
          # A loop to make threads busy until we `join` them
          true while wait_for_it

          yield i
        end
      end
    end

    wait_for_it = false
    threads.each(&:join)
  end
end
