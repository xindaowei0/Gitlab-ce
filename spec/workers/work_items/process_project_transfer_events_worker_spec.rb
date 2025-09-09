# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::ProcessProjectTransferEventsWorker, feature_category: :portfolio_management do
  let_it_be(:old_parent) { create(:group) }
  let_it_be(:new_parent) { create(:group) }
  let_it_be(:project) { create(:project, namespace: new_parent) }

  let(:project_id) { project.id }
  let(:namespace) { project.project_namespace }
  let(:worker) { described_class.new }

  let(:update_traversal_id_service) { WorkItems::UpdateNamespaceTraversalIdsService }

  let(:event) do
    ::Projects::ProjectTransferedEvent.new(data: {
      project_id: project_id,
      old_namespace_id: old_parent.id,
      old_root_namespace_id: old_parent.id,
      new_namespace_id: new_parent.id,
      new_root_namespace_id: new_parent.id
    })
  end

  it 'has the `until_executing` deduplicate strategy' do
    expect(described_class.get_deduplicate_strategy).to eq(:until_executing)
  end

  it_behaves_like 'subscribes to event'

  describe '#handle_event' do
    subject(:handle_event) { worker.handle_event(event) }

    before do
      allow(update_traversal_id_service).to receive(:execute)
    end

    it 'calls the service layer logic' do
      handle_event

      expect(update_traversal_id_service).to have_received(:execute).with(namespace)
    end

    context 'when the service fails to obtain lock' do
      before do
        allow(update_traversal_id_service).to receive(:execute)
          .and_raise(Gitlab::ExclusiveLeaseHelpers::FailedToObtainLockError)
        allow(Gitlab::AppLogger).to receive(:info)
      end

      it 'schedules a new job' do
        expect(described_class).to receive(:perform_in)
          .with(described_class::RETRY_IN_IF_LOCKED, event.class.name, event.data)

        expect(Sidekiq.logger).to receive(:info).once.with(
          class: described_class.name,
          message: "Couldn't obtain the lock. Rescheduling the job.",
          project_id: project_id
        )

        handle_event
      end
    end

    context 'when there is no project associated with the event' do
      let(:project_id) { non_existing_record_id }

      it 'does not call the service layer logic' do
        handle_event

        expect(update_traversal_id_service).not_to have_received(:execute)
      end
    end
  end
end
