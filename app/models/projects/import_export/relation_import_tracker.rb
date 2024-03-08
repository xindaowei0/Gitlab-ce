# frozen_string_literal: true

module Projects
  module ImportExport
    class RelationImportTracker < ApplicationRecord
      belongs_to :project

      validates :project, presence: true
      validates :status, presence: true
      validates :relation, presence: true

      enum :relation, { issues: 0, merge_requests: 1, ci_pipelines: 2, milestones: 3 }

      state_machine :status, initial: :created do
        state :created, value: 0
        state :started, value: 1
        state :finished, value: 2
        state :failed, value: 3

        event :start do
          transition created: :started
        end

        event :finish do
          transition started: :finished
        end

        event :fail_op do
          transition %i[created started] => :failed
        end
      end

      def stale?
        return false if finished? || failed?

        created_at.before?(24.hours.ago)
      end
    end
  end
end
