# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateTriggerToInsertChangeLogs < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::SchemaHelpers

  FUNCTION_NAME = 'insert_log_to_vulnerability_change_logs'
  TRIGGER_NAME = 'trigger_adding_logs_to_vulnerability_change_logs'

  milestone '18.1'

  def up
    connection.execute(<<~SQL)
      CREATE OR REPLACE FUNCTION #{FUNCTION_NAME}() RETURNS trigger
        LANGUAGE plpgsql
        AS $$
          DECLARE
            int_op smallint;
          BEGIN
            int_op := CASE TG_OP
                        WHEN 'INSERT' THEN 0
                        WHEN 'UPDATE' THEN 1
                        WHEN 'DELETE' THEN 2
                        ELSE 3
                      END;

            INSERT INTO vulnerability_change_logs (vulnerability_id, date, project_id, status, op, created_at, updated_at)
              VALUES (COALESCE(NEW.id, OLD.id), CURRENT_DATE, COALESCE(NEW.project_id, OLD.project_id), 0, int_op, NOW(), NOW());

            NOTIFY vulnerability_changed;

            RETURN NULL;
          END
        $$;
    SQL

    create_trigger('vulnerabilities', TRIGGER_NAME, FUNCTION_NAME, fires: 'AFTER INSERT OR DELETE OR UPDATE')
  end

  def down
    drop_trigger('vulnerabilities', TRIGGER_NAME)
    drop_function(FUNCTION_NAME)
  end
end
