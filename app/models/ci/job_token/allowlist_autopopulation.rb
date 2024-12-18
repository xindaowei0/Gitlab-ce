# frozen_string_literal: true

module Ci
  module JobToken
    class AllowlistAutopopulation < Ci::ApplicationRecord
      self.table_name = 'ci_job_token_allowlist_autopopulations'

      belongs_to :project
      belongs_to :user

      enum :status, { created: 0, enqueued: 1, processing: 2, failed: 3, completed: 4 }
      enum :job_type, { autopopulate: 0, clear: 1 }

      def self.job_in_progress?(project_id)
        where(project_id: project_id, status: [:created, :enqueued, :processing]).exists?
      end
    end
  end
end
