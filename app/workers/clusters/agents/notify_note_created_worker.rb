# frozen_string_literal: true

module Clusters
  module Agents
    class NotifyNoteCreatedWorker
      include ApplicationWorker
      include ClusterAgentQueue

      deduplicate :until_executed, including_scheduled: true
      idempotent!

      urgency :low
      data_consistency :delayed

      def perform(note_id)
        return unless note = ::Note.find_by_id(note_id)

        Gitlab::Kas::Client.new.send_note_created_event(note: note)
      end
    end
  end
end
