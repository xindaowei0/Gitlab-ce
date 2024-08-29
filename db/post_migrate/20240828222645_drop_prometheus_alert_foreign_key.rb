# frozen_string_literal: true

class DropPrometheusAlertForeignKey < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  ALERTS_FK_NAME = 'fk_51ab4b6089'

  def up
    with_lock_retries do
      remove_foreign_key_if_exists :alert_management_alerts, :prometheus_alerts, name: ALERTS_FK_NAME
    end
  end

  # Original SQL:
  #
  # ALTER TABLE ONLY alert_management_alerts
  #     ADD CONSTRAINT fk_51ab4b6089 FOREIGN KEY (prometheus_alert_id) REFERENCES prometheus_alerts(id)
  #     ON DELETE CASCADE;
  #
  def down
    add_concurrent_foreign_key :alert_management_alerts, :prometheus_alerts,
      column: :prometheus_alert_id,
      name: ALERTS_FK_NAME
  end
end
