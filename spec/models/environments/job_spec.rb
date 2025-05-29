# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Environments::Job, feature_category: :environment_management do
  it { is_expected.to belong_to(:environment).required }
  it { is_expected.to belong_to(:project).required }
  it { is_expected.to belong_to(:pipeline).with_foreign_key(:ci_pipeline_id).required }
  it { is_expected.to belong_to(:build).with_foreign_key(:ci_build_id).optional }
  it { is_expected.to belong_to(:bridge).with_foreign_key(:ci_bridge_id).optional }
  it { is_expected.to belong_to(:deployment).optional }

  describe 'validations' do
    let_it_be(:project) { create(:project) }

    context 'for a build job' do
      let_it_be(:job_environment) { build(:job_environment, :build, project: project) }

      it { expect(job_environment).to validate_uniqueness_of(:ci_build_id).scoped_to(:environment_id) }

      it 'does not allow a bridge to be assigned' do
        job_environment.bridge = Ci::Bridge.new
        job_environment.validate

        expect(job_environment.errors[:base]).to include('one of build or bridge must be present')
      end
    end

    context 'for a bridge job' do
      let_it_be(:job_environment) { build(:job_environment, :bridge, project: project) }

      it { expect(job_environment).to validate_uniqueness_of(:ci_bridge_id).scoped_to(:environment_id) }

      it 'does not allow a build to be assigned' do
        job_environment.build = Ci::Build.new
        job_environment.validate

        expect(job_environment.errors[:base]).to include('one of build or bridge must be present')
      end
    end

    context 'without a bridge or build' do
      let_it_be(:job_environment) { build(:job_environment, project: project) }

      it 'does not allow no associated job' do
        job_environment.validate

        expect(job_environment.errors[:base]).to include('one of build or bridge must be present')
      end
    end
  end

  describe '#job' do
    subject { job_environment.job }

    context 'when the job is a build' do
      let(:job) { build_stubbed(:ci_build) }
      let(:job_environment) { build_stubbed(:job_environment, build: job) }

      it { is_expected.to eq(job) }
    end

    context 'when the job is a bridge' do
      let(:job) { build_stubbed(:ci_bridge) }
      let(:job_environment) { build_stubbed(:job_environment, bridge: job) }

      it { is_expected.to eq(job) }
    end
  end

  describe '#job=' do
    before do
      job_environment.job = job
    end

    context 'when the job is a build' do
      let(:job) { build_stubbed(:ci_build) }
      let(:job_environment) { build_stubbed(:job_environment, build: job) }

      it 'assigns the build and not the bridge' do
        expect(job_environment.build).to eq(job)
        expect(job_environment.bridge).to be_nil
      end
    end

    context 'when the job is a bridge' do
      let(:job) { build_stubbed(:ci_bridge) }
      let(:job_environment) { build_stubbed(:job_environment, bridge: job) }

      it 'assigns the bridge and not the build' do
        expect(job_environment.bridge).to eq(job)
        expect(job_environment.build).to be_nil
      end
    end
  end
end
