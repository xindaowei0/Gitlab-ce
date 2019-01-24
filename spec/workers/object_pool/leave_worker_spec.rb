# frozen_string_literal: true

require 'spec_helper'

describe ObjectPool::LeaveWorker do
  let(:pool) { create(:pool_repository, :ready) }
  let(:project) { pool.source_project }
  let(:repository) { project.repository }

  subject { described_class.new }

  before do
    pool.link_repository(repository)
  end

  describe '#perform' do
    context "when the pool is not joinable" do
      it "doesn't raise an error" do
        expect do
          subject.perform(project, pool.id)
        end.not_to raise_error
      end
    end

    context 'when the pool has been joined before' do
      before do
        project.reference_counter.increase
      end

      it 'succeeds in joining' do
        expect do
          subject.perform(project, pool.id)
        end.to raise_error(ObjectPool::LeaveWorker::LeaveWorkerFailure)
      end
    end
  end
end
