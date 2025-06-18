# frozen_string_literal: true

class RemoveProjectAlertingSettings < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def up
    drop_table :project_alerting_settings
  end

  def down
    execute <<~SQL
      CREATE TABLE project_alerting_settings (
        project_id bigint NOT NULL,
        encrypted_token character varying NOT NULL,
        encrypted_token_iv character varying NOT NULL
      );

      ALTER TABLE ONLY project_alerting_settings
        ADD CONSTRAINT project_alerting_settings_pkey PRIMARY KEY (project_id);

      ALTER TABLE ONLY project_alerting_settings
        ADD CONSTRAINT fk_rails_27a84b407d FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
    SQL
  end
end
