# frozen_string_literal: true

module WorkItems
  class ProcessProjectTransferEventsWorker
    include Gitlab::EventStore::Subscriber
    include Gitlab::ExclusiveLeaseHelpers

    data_consistency :sticky
    idempotent!
    deduplicate :until_executing, including_scheduled: true

    feature_category :portfolio_management

    RETRY_IN_IF_LOCKED = 20.seconds

    def handle_event(event)
      project = Project.find_by_id(event.data[:project_id])
      return unless project

      WorkItems::UpdateNamespaceTraversalIdsService.execute(project.project_namespace)
    rescue Gitlab::ExclusiveLeaseHelpers::FailedToObtainLockError
      Sidekiq.logger.info(
        class: self.class.name,
        message: "Couldn't obtain the lock. Rescheduling the job.",
        project_id: project.id
      )

      handle_event_in(RETRY_IN_IF_LOCKED, event)
    end
  end
end
