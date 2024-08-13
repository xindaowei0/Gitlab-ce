# frozen_string_literal: true

class CreateTempIntegrationsTable < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def up
    execute <<-SQL
      CREATE TABLE temp_integrations (
          id                                BIGINT NOT NULL,
          project_id                        BIGINT NOT NULL,
          created_at                        timestamp with time zone NOT NULL,
          updated_at                        timestamp with time zone NOT NULL,
          active                            BOOLEAN DEFAULT FALSE NOT NULL,
          push_events                       BOOLEAN DEFAULT TRUE,
          issues_events                     BOOLEAN DEFAULT TRUE,
          merge_requests_events             BOOLEAN DEFAULT TRUE,
          tag_push_events                   BOOLEAN DEFAULT TRUE,
          note_events                       BOOLEAN DEFAULT TRUE NOT NULL,
          category                          VARCHAR,
          wiki_page_events                  BOOLEAN DEFAULT TRUE,
          pipeline_events                   BOOLEAN DEFAULT FALSE NOT NULL,
          confidential_issues_events        BOOLEAN DEFAULT TRUE NOT NULL,
          commit_events                     BOOLEAN DEFAULT TRUE NOT NULL,
          job_events                        BOOLEAN DEFAULT FALSE NOT NULL,
          confidential_note_events          BOOLEAN DEFAULT TRUE,
          deployment_events                 BOOLEAN DEFAULT FALSE NOT NULL,
          comment_on_event_enabled          BOOLEAN DEFAULT TRUE NOT NULL,
          instance                          BOOLEAN DEFAULT FALSE NOT NULL,
          comment_detail                    SMALLINT,
          inherit_from_id                   BIGINT NOT NULL,
          alert_events                      BOOLEAN,
          group_id                          BIGINT NOT NULL,
          type_new                          TEXT,
          vulnerability_events              BOOLEAN DEFAULT FALSE NOT NULL,
          archive_trace_events              BOOLEAN DEFAULT FALSE NOT NULL,
          encrypted_properties              BYTEA,
          encrypted_properties_iv           BYTEA,
          incident_events                   BOOLEAN DEFAULT FALSE NOT NULL,
          group_mention_events              BOOLEAN DEFAULT FALSE NOT NULL,
          group_confidential_mention_events BOOLEAN DEFAULT FALSE NOT NULL,
          PRIMARY KEY (id, instance)
      ) PARTITION BY LIST (instance);

      CREATE TABLE temp_integrations_instance PARTITION OF temp_integrations
      FOR VALUES IN (true);

      CREATE TABLE temp_integrations_non_instance PARTITION OF temp_integrations
      FOR VALUES IN (false);
    SQL
  end

  def down
    drop_table :temp_integrations
  end
end
