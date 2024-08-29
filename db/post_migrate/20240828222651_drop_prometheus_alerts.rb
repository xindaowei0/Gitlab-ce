# frozen_string_literal: true

class DropPrometheusAlerts < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  TABLE_NAME = :prometheus_alerts
  UNIQUE_INDEX_NAME = :index_prometheus_alerts_metric_environment
  ENVIRONMENT_INDEX_NAME = :index_prometheus_alerts_on_environment_id
  METRIC_INDEX_NAME = :index_prometheus_alerts_on_prometheus_metric_id
  ENVIRONMENTS_FK_NAME = 'fk_rails_6d9b283465'
  METRICS_FK_NAME = 'fk_rails_e6351447ec'
  PROJECTS_FK_NAME = 'fk_rails_f0e8db86aa'

  def up
    drop_table TABLE_NAME, if_exists: true
  end

  # Original SQL:
  #
  # CREATE TABLE prometheus_alerts (
  #   id integer NOT NULL,
  #   created_at timestamp with time zone NOT NULL,
  #   updated_at timestamp with time zone NOT NULL,
  #   threshold double precision NOT NULL,
  #   operator integer NOT NULL,
  #   environment_id integer NOT NULL,
  #   project_id integer NOT NULL,
  #   prometheus_metric_id integer NOT NULL,
  #   runbook_url text,
  #   CONSTRAINT check_cb76d7e629 CHECK ((char_length(runbook_url) <= 255))
  # );
  #
  # CREATE UNIQUE INDEX index_prometheus_alerts_metric_environment ON prometheus_alerts
  #     USING btree (project_id, prometheus_metric_id, environment_id);
  #
  # CREATE INDEX index_prometheus_alerts_on_environment_id ON prometheus_alerts USING btree (environment_id);
  #
  # CREATE INDEX index_prometheus_alerts_on_prometheus_metric_id ON prometheus_alerts
  #     USING btree (prometheus_metric_id);
  #
  # ALTER TABLE ONLY prometheus_alerts
  #     ADD CONSTRAINT fk_rails_6d9b283465 FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE CASCADE;
  #
  # ALTER TABLE ONLY prometheus_alerts
  #     ADD CONSTRAINT fk_rails_e6351447ec FOREIGN KEY (prometheus_metric_id) REFERENCES prometheus_metrics(id)
  #     ON DELETE CASCADE;
  #
  # ALTER TABLE ONLY prometheus_alerts
  #     ADD CONSTRAINT fk_rails_f0e8db86aa FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
  #
  def down
    create_table TABLE_NAME do |t|
      t.timestamps_with_timezone null: false
      t.decimal :threshold, null: false, precision: 2
      t.integer :operator, null: false
      t.integer :environment_id, null: false
      t.integer :project_id, null: false
      t.integer :prometheus_metric_id, null: false
      t.text :runbook_url, limit: 255

      t.index [:project_id, :prometheus_metric_id, :environment_id], name: UNIQUE_INDEX_NAME
      t.index :environment_id, name: ENVIRONMENT_INDEX_NAME
      t.index :prometheus_metric_id, name: METRIC_INDEX_NAME
    end

    add_concurrent_foreign_key TABLE_NAME, :environments,
      column: :environment_id,
      name: ENVIRONMENTS_FK_NAME

    add_concurrent_foreign_key TABLE_NAME, :prometheus_metrics,
      column: :prometheus_metric_id,
      name: METRICS_FK_NAME

    add_concurrent_foreign_key TABLE_NAME, :projects,
      column: :project_id,
      name: PROJECTS_FK_NAME
  end
end
