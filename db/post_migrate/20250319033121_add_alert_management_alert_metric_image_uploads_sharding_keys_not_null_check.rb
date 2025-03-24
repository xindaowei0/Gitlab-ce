# frozen_string_literal: true

class AddAlertManagementAlertMetricImageUploadsShardingKeysNotNullCheck < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_not_null_constraint :alert_management_alert_metric_image_uploads, :project_id
  end

  def down
    remove_not_null_constraint :alert_management_alert_metric_image_uploads, :project_id
  end
end
