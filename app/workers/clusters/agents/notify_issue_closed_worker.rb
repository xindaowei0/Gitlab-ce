# frozen_string_literal: true

module Clusters
  module Agents
    class NotifyIssueClosedWorker
      include ApplicationWorker
      include ClusterAgentQueue

      deduplicate :until_executed, including_scheduled: true
      idempotent!

      urgency :low
      data_consistency :delayed

      def perform(issue_id)
        return unless issue = ::Issue.find_by_id(issue_id)

        Gitlab::Kas::Client.new.send_issue_closed_event(issue: issue)
      end
    end
  end
end
