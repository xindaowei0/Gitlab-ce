# frozen_string_literal: true

class DropIssuesPrometheusAlertEvents < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  TABLE_NAME = :issues_prometheus_alert_events
  PRIMARY_KEY = :issues_prometheus_alert_events_pkey
  INDEX_NAME = :issue_id_issues_prometheus_alert_events_index
  EVENTS_FK_NAME = 'fk_rails_b32edb790f'
  ISSUES_FK_NAME = 'fk_rails_db5b756534'

  def up
    drop_table TABLE_NAME, if_exists: true
  end

  # Original SQL:
  #
  # CREATE TABLE issues_prometheus_alert_events (
  #   issue_id bigint NOT NULL,
  #   prometheus_alert_event_id bigint NOT NULL,
  #   created_at timestamp with time zone NOT NULL,
  #   updated_at timestamp with time zone NOT NULL
  # );
  #
  # CREATE INDEX issue_id_issues_prometheus_alert_events_index ON issues_prometheus_alert_events
  #     USING btree (prometheus_alert_event_id);
  #
  # ALTER TABLE ONLY issues_prometheus_alert_events
  #     ADD CONSTRAINT issues_prometheus_alert_events_pkey PRIMARY KEY (issue_id, prometheus_alert_event_id);
  #
  # ALTER TABLE ONLY issues_prometheus_alert_events
  #     ADD CONSTRAINT fk_rails_b32edb790f FOREIGN KEY (prometheus_alert_event_id)
  #     REFERENCES prometheus_alert_events(id) ON DELETE CASCADE;
  #
  # ALTER TABLE ONLY issues_prometheus_alert_events
  #     ADD CONSTRAINT fk_rails_db5b756534 FOREIGN KEY (issue_id) REFERENCES issues(id) ON DELETE CASCADE;
  #
  def down
    create_table TABLE_NAME, id: false do |t|
      t.bigint :issue_id, null: false
      t.bigint :prometheus_alert_event_id, null: false
      t.timestamps_with_timezone null: false

      t.index :prometheus_alert_event_id, name: INDEX_NAME
    end

    execute "ALTER TABLE ONLY #{TABLE_NAME} ADD CONSTRAINT #{PRIMARY_KEY} " \
      "PRIMARY KEY (issue_id, prometheus_alert_event_id)"

    add_concurrent_foreign_key TABLE_NAME, :prometheus_alert_events,
      column: :prometheus_alert_event_id,
      name: EVENTS_FK_NAME

    add_concurrent_foreign_key TABLE_NAME, :issues,
      column: :issue_id,
      name: ISSUES_FK_NAME
  end
end
