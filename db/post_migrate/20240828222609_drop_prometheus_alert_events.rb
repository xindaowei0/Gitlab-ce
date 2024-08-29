# frozen_string_literal: true

class DropPrometheusAlertEvents < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  TABLE_NAME = :prometheus_alert_events
  UNIQUE_INDEX_NAME = :index_prometheus_alert_event_scoped_payload_key
  STATUS_INDEX = :index_prometheus_alert_events_on_project_id_and_status
  ALERTS_FK_NAME = 'fk_rails_106f901176'
  PROJECT_FK_NAME = 'fk_rails_4675865839'

  def up
    drop_table TABLE_NAME, if_exists: true
  end

  # Original SQL:
  #
  # CREATE TABLE prometheus_alert_events (
  #   id bigint NOT NULL,
  #   project_id integer NOT NULL,
  #   prometheus_alert_id integer NOT NULL,
  #   started_at timestamp with time zone NOT NULL,
  #   ended_at timestamp with time zone,
  #   status smallint,
  #   payload_key character varying
  # );
  #
  # CREATE UNIQUE INDEX index_prometheus_alert_event_scoped_payload_key ON prometheus_alert_events
  #     USING btree (prometheus_alert_id, payload_key);
  #
  # CREATE INDEX index_prometheus_alert_events_on_project_id_and_status ON prometheus_alert_events
  #     USING btree (project_id, status);
  #
  # ALTER TABLE ONLY prometheus_alert_events
  #     ADD CONSTRAINT fk_rails_106f901176 FOREIGN KEY (prometheus_alert_id) REFERENCES prometheus_alerts(id)
  #     ON DELETE CASCADE;
  #
  # ALTER TABLE ONLY prometheus_alert_events
  #     ADD CONSTRAINT fk_rails_4675865839 FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
  #
  def down
    create_table TABLE_NAME do |t|
      t.integer :project_id, null: false
      t.integer :prometheus_alert_id, null: false
      t.datetime_with_timezone :started_at, null: false
      t.datetime_with_timezone :ended_at
      t.integer :status
      t.text :payload_key, null: false # rubocop:disable Migration/AddLimitToTextColumns -- return table to same state

      t.index [:prometheus_alert_id, :payload_key], name: UNIQUE_INDEX_NAME, unique: true
      t.index [:project_id, :status], name: STATUS_INDEX
    end

    add_concurrent_foreign_key TABLE_NAME, :prometheus_alerts,
      column: :prometheus_alert_id,
      name: ALERTS_FK_NAME

    add_concurrent_foreign_key TABLE_NAME, :projects,
      column: :project_id,
      name: PROJECT_FK_NAME
  end
end
