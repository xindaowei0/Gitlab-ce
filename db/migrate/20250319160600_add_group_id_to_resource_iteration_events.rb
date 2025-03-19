# frozen_string_literal: true

class AddGroupIdToResourceIterationEvents < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    add_column :resource_iteration_events, :group_id, :bigint, null: false, default: 0
  end
end
