# frozen_string_literal: true

module Clusters
  module Agents
    class NotifyIssueCreatedWorker
      include ApplicationWorker
      include ClusterAgentQueue

      deduplicate :until_executed, including_scheduled: true
      idempotent!

      urgency :low
      data_consistency :delayed

      def perform(issue_id, action = 'create')
        return unless issue = ::Issue.find_by_id(issue_id)

        client = Gitlab::Kas::Client.new

        if action == 'create'
          client.send_issue_created_event(issue: issue)
        elsif action == 'update'
          client.send_issue_updated_event(issue: issue)
        end
      end
    end
  end
end
