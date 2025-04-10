# frozen_string_literal: true

class ChangeCloudConnectorAccessDataColumnNull < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.11'

  def up
    change_column_null :cloud_connector_access, :data, true
  end

  def down
    change_column_null :cloud_connector_access, :data, false
  end
end
