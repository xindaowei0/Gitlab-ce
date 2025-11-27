# frozen_string_literal: true

class AddFoundationalAgentStatusesToNamespaceSettings < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  def change
    add_column :namespace_ai_settings, :foundational_agents_statuses, :jsonb, default: [], null: false
  end
end
