# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::StuckBuilds::DropPendingService, feature_category: :continuous_integration do
  let_it_be(:runner) { create(:ci_runner) }
  let_it_be(:pipeline) { create(:ci_empty_pipeline) }
  let_it_be_with_reload(:job) { create(:ci_build, pipeline: pipeline) }

  let(:created_at) {}
  let(:updated_at) {}

  subject(:service) { described_class.new }

  before do
    job_attributes = { status: status }
    job_attributes[:created_at] = created_at if created_at
    job_attributes[:updated_at] = updated_at if updated_at
    job_attributes.compact!

    job.update!(job_attributes)
  end

  context 'when job is pending' do
    let(:status) { 'pending' }

    context 'when job is not stuck' do
      before do
        allow_next_found_instance_of(Ci::Build) do |build|
          allow(build).to receive(:stuck?).and_return(false)
        end
      end

      context 'when job was updated_at more than 1 day ago' do
        let(:updated_at) { 1.5.days.ago }

        context 'when created_at is the same as updated_at' do
          let(:created_at) { 1.5.days.ago }

          it_behaves_like 'job is dropped with failure reason', 'stuck_or_timeout_failure'
          it_behaves_like 'when invalid dooms the job bypassing validations'
        end

        context 'when created_at is before updated_at' do
          let(:created_at) { 3.days.ago }

          it_behaves_like 'job is dropped with failure reason', 'stuck_or_timeout_failure'
          it_behaves_like 'when invalid dooms the job bypassing validations'
        end
      end

      context 'when job was updated less than 1 day ago' do
        let(:updated_at) { 6.hours.ago }

        context 'when created_at is the same as updated_at' do
          let(:created_at) { 1.5.days.ago }

          it_behaves_like 'job is unchanged'
        end

        context 'when created_at is before updated_at' do
          let(:created_at) { 3.days.ago }

          it_behaves_like 'job is unchanged'
        end
      end

      context 'when job was updated more than 1 hour ago' do
        let(:updated_at) { 2.hours.ago }

        context 'when created_at is the same as updated_at' do
          let(:created_at) { 2.hours.ago }

          it_behaves_like 'job is unchanged'
        end

        context 'when created_at is before updated_at' do
          let(:created_at) { 3.days.ago }

          it_behaves_like 'job is unchanged'
        end
      end
    end

    context 'when job is stuck' do
      before do
        allow_next_found_instance_of(Ci::Build) do |build|
          allow(build).to receive(:stuck?).and_return(true)
        end
      end

      context 'when job was updated_at more than 1 hour ago' do
        let(:updated_at) { 1.5.hours.ago }

        context 'when created_at is the same as updated_at' do
          let(:created_at) { 1.5.hours.ago }

          it_behaves_like 'job is dropped with failure reason', 'stuck_or_timeout_failure'
          it_behaves_like 'when invalid dooms the job bypassing validations'
        end

        context 'when created_at is before updated_at' do
          let(:created_at) { 3.days.ago }

          it_behaves_like 'job is dropped with failure reason', 'stuck_or_timeout_failure'
          it_behaves_like 'when invalid dooms the job bypassing validations'
        end
      end

      context 'when job was updated in less than 1 hour ago' do
        let(:updated_at) { 30.minutes.ago }

        context 'when created_at is the same as updated_at' do
          let(:created_at) { 30.minutes.ago }

          it_behaves_like 'job is unchanged'
        end

        context 'when created_at is before updated_at' do
          let(:created_at) { 2.days.ago }

          it_behaves_like 'job is unchanged'
        end
      end
    end
  end

  context 'when job is waiting for runner acknowledgment' do
    let_it_be_with_reload(:job) { create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner) }
    let_it_be(:created_at) { 1.5.days.ago }

    let(:status) { 'waiting_for_runner_ack' }

    context "when job hasn't been updated in a long time" do
      let(:updated_at) { described_class::BUILD_PENDING_OUTDATED_WAITING_FOR_ACK_TIMEOUT.ago }

      it_behaves_like 'job is dropped with failure reason', 'runner_provisioning_timeout'
      it_behaves_like 'when invalid dooms the job bypassing validations'
    end

    context 'when job has been updated recently' do
      let(:updated_at) { 30.minutes.ago }

      it_behaves_like 'job is unchanged'
    end

    context 'when processing multiple jobs in batches' do
      let_it_be_with_reload(:jobs) do
        create_list(:ci_build, 5,
          :waiting_for_runner_ack,
          pipeline: pipeline,
          runner: runner,
          created_at: created_at
        )
      end

      let_it_be_with_reload(:recently_updated_jobs) do
        create_list(:ci_build, 2,
          :waiting_for_runner_ack,
          pipeline: pipeline,
          runner: runner,
          created_at: created_at
        )
      end

      before_all do
        jobs.each do |job|
          job.update!(updated_at: described_class::BUILD_PENDING_OUTDATED_WAITING_FOR_ACK_TIMEOUT.ago)
        end

        recently_updated_jobs.each do |job|
          job.update!(updated_at: 30.minutes.ago)
        end
      end

      before do
        stub_const('Ci::StuckBuilds::DropHelpers::BATCH_SIZE', 2)
      end

      it 'drops jobs with runner_provisioning_timeout reason' do
        service.execute

        expect(jobs.map(&:reload).map(&:status)).to all(eql 'failed')
        expect(jobs.map(&:failure_reason)).to all(eql 'runner_provisioning_timeout')
      end

      it 'does not change the status of jobs that have been updated recently' do
        expect { service.execute }.not_to change { recently_updated_jobs.map(&:status) }
      end
    end
  end

  context 'when job is running' do
    let(:status) { 'running' }

    context 'when job was updated_at more than an hour ago' do
      let(:updated_at) { 2.hours.ago }

      it_behaves_like 'job is unchanged'
    end

    context 'when job was updated in less than 1 hour ago' do
      let(:updated_at) { 30.minutes.ago }

      it_behaves_like 'job is unchanged'
    end
  end

  %w[success skipped failed canceled].each do |status|
    context "when job is #{status}" do
      let(:status) { status }
      let(:updated_at) { 2.days.ago }

      context 'when created_at is the same as updated_at' do
        let(:created_at) { 2.days.ago }

        it_behaves_like 'job is unchanged'
      end

      context 'when created_at is before updated_at' do
        let(:created_at) { 3.days.ago }

        it_behaves_like 'job is unchanged'
      end
    end
  end

  context 'for deleted project' do
    let(:status) { 'running' }
    let(:updated_at) { 2.days.ago }

    before do
      job.project.update!(pending_delete: true)
    end

    it_behaves_like 'job is unchanged'
  end
end
