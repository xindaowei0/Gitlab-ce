# frozen_string_literal: true

module Clusters
  module Agents
    module Autoflow
      class IssueCreatedEventWorker
        include Gitlab::EventStore::Subscriber

        idempotent!

        AUTOFLOW_EVENTS_ISSUE_CREATED_TYPE = "com.gitlab.events.issue_created"

        def handle_event(event)
          project = ::Project.find_by_id(event.data[:project_id])

          client = Gitlab::Kas::Client.new
          client.send_autoflow_event(
            project: project,
            type: AUTOFLOW_EVENTS_ISSUE_CREATED_TYPE,
            id: SecureRandom.uuid,
            data: {
              issue: {
                id: event.data[:issue_id]
              }
            }
          )
        end
      end
    end
  end
end
