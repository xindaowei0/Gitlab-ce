# frozen_string_literal: true

require 'spec_helper'

describe Projects::GitDeduplicationService do
  let(:pool) { create(:pool_repository, :ready) }
  let(:project) { create(:project, :repository) }
  subject { described_class.new(project) }

  describe '#execute' do

    context 'when there is not already a lease' do
      before do
        allow(subject).to receive(:try_obtain_lease).and_return(:the_uuid)
      end

      context 'when the project does not have a pool repository' do
        let(:project) { create(:project, :repository) }

        it 'calls disconnect_git_alternates' do
          expect(project.repository).to receive(:disconnect_alternates)

          subject.execute
        end
      end

      context 'when the project has a pool repository' do
        let(:project) { create(:project, :repository, pool_repository: pool) }

        context 'when the project is a source project' do
          subject { described_class.new(pool.source_project) }

          it 'calls fetch when the project is a source project' do
            expect(pool.object_pool).to receive(:fetch)

            subject.execute
          end
        end

        it 'links the repository to the object pool' do
          expect(project).to receive(:link_pool_repository)

          subject.execute
        end
      end

      context 'when a lease is already out' do
        before do
          allow(subject).to receive(:try_obtain_lease).and_return(nil)
        end
        it 'fails when a lease is already out' do
          expect{ subject.execute }.to raise_error(Projects::GitDeduplicationService::LeaseTaken)
        end
      end
    end
  end
end
