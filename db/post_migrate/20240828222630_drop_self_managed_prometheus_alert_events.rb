# frozen_string_literal: true

class DropSelfManagedPrometheusAlertEvents < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  TABLE_NAME = :self_managed_prometheus_alert_events
  UNIQUE_INDEX_NAME = :idx_project_id_payload_key_self_managed_prometheus_alert_events
  ENVIRONMENT_INDEX = :index_self_managed_prometheus_alert_events_on_environment_id
  PROJECTS_FK_NAME = 'fk_rails_3936dadc62'
  ENVIRONMENTS_FK_NAME = 'fk_rails_39d83d1b65'

  def up
    drop_table TABLE_NAME, if_exists: true
  end

  # Original SQL:
  #
  # CREATE TABLE self_managed_prometheus_alert_events (
  #   id bigint NOT NULL,
  #   project_id bigint NOT NULL,
  #   environment_id bigint,
  #   started_at timestamp with time zone NOT NULL,
  #   ended_at timestamp with time zone,
  #   status smallint NOT NULL,
  #   title character varying(255) NOT NULL,
  #   query_expression character varying(255),
  #   payload_key character varying(255) NOT NULL
  # );
  #
  # CREATE UNIQUE INDEX idx_project_id_payload_key_self_managed_prometheus_alert_events
  #     ON self_managed_prometheus_alert_events USING btree (project_id, payload_key);
  #
  # CREATE INDEX index_self_managed_prometheus_alert_events_on_environment_id ON self_managed_prometheus_alert_events
  #     USING btree (environment_id);
  #
  # ALTER TABLE ONLY self_managed_prometheus_alert_events
  #     ADD CONSTRAINT fk_rails_3936dadc62 FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
  #
  # ALTER TABLE ONLY self_managed_prometheus_alert_events
  #     ADD CONSTRAINT fk_rails_39d83d1b65 FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE CASCADE;
  #
  def down
    create_table TABLE_NAME do |t|
      t.bigint :project_id, null: false
      t.bigint :environment_id
      t.datetime_with_timezone :started_at, null: false
      t.datetime_with_timezone :ended_at
      t.integer :status, null: false
      t.text :title, limit: 255, null: false
      t.text :query_expression, limit: 255
      t.text :payload_key, limit: 255, null: false

      t.index [:project_id, :payload_key], name: UNIQUE_INDEX_NAME, unique: true
      t.index :environment_id, name: ENVIRONMENT_INDEX
    end

    add_concurrent_foreign_key TABLE_NAME, :projects,
      column: :project_id,
      name: PROJECTS_FK_NAME

    add_concurrent_foreign_key TABLE_NAME, :environments,
      column: :environment_id,
      name: ENVIRONMENTS_FK_NAME
  end
end
