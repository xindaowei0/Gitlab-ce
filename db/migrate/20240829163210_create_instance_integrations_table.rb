# frozen_string_literal: true

class CreateInstanceIntegrationsTable < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def up
    execute <<-SQL
      CREATE TABLE instance_integrations (
          id                                INTEGER DEFAULT nextval('integrations_id_seq'::regclass) NOT NULL PRIMARY KEY,
          project_id                        BIGINT DEFAULT NULL,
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
          instance                          BOOLEAN DEFAULT TRUE NOT NULL,
          comment_detail                    SMALLINT,
          inherit_from_id                   BIGINT,
          alert_events                      BOOLEAN,
          group_id                          BIGINT DEFAULT NULL,
          type_new                          TEXT,
          vulnerability_events              BOOLEAN DEFAULT FALSE NOT NULL,
          archive_trace_events              BOOLEAN DEFAULT FALSE NOT NULL,
          encrypted_properties              BYTEA,
          encrypted_properties_iv           BYTEA,
          incident_events                   BOOLEAN DEFAULT FALSE NOT NULL,
          group_mention_events              BOOLEAN DEFAULT FALSE NOT NULL,
          group_confidential_mention_events BOOLEAN DEFAULT FALSE NOT NULL
      );
    SQL
  end

  def down
    drop_table :instance_integrations
  end
end
