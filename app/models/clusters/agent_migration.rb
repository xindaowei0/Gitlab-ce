# frozen_string_literal: true

module Clusters
  class AgentMigration < ApplicationRecord
    self.table_name = 'cluster_agent_migrations'

    belongs_to :cluster
    belongs_to :project
    belongs_to :agent
    belongs_to :issue, optional: true

    enum :agent_install_status, {
      pending: 0,
      in_progress: 1,
      success: 2,
      error: 3
    }, default: :pending, prefix: true

    validates :cluster, uniqueness: true
    validates :agent_install_message, length: { maximum: 255 }
  end
end
