# frozen_string_literal: true

class AddProjectIdToPushEventPayloads < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :push_event_payloads, :project_id, :bigint
  end
end
