# frozen_string_literal: true

class RemoveGrafanaIntegrations < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  def up
    drop_table :grafana_integrations
  end

  def down
    execute <<~SQL
      CREATE TABLE grafana_integrations (
        id bigint NOT NULL,
        project_id bigint NOT NULL,
        created_at timestamp with time zone NOT NULL,
        updated_at timestamp with time zone NOT NULL,
        encrypted_token character varying(255) NOT NULL,
        encrypted_token_iv character varying(255) NOT NULL,
        grafana_url character varying(1024) NOT NULL,
        enabled boolean DEFAULT false NOT NULL
      );

      CREATE SEQUENCE grafana_integrations_id_seq
          START WITH 1
          INCREMENT BY 1
          NO MINVALUE
          NO MAXVALUE
          CACHE 1;

      ALTER SEQUENCE grafana_integrations_id_seq OWNED BY grafana_integrations.id;

      ALTER TABLE ONLY grafana_integrations ALTER COLUMN id SET DEFAULT nextval('grafana_integrations_id_seq'::regclass);

      ALTER TABLE ONLY grafana_integrations ADD CONSTRAINT grafana_integrations_pkey PRIMARY KEY (id);

      CREATE INDEX index_grafana_integrations_on_enabled ON grafana_integrations USING btree (enabled) WHERE (enabled IS TRUE);

      CREATE INDEX index_grafana_integrations_on_project_id ON grafana_integrations USING btree (project_id);
    SQL
  end
end
