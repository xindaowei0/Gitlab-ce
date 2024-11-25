# frozen_string_literal: true

class AddInstanceIntegrationIdColumnToZentaoTrackerData < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    add_column :zentao_tracker_data, :instance_integration_id, :bigint
  end
end
