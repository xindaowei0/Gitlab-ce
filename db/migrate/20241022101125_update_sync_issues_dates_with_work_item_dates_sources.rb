# frozen_string_literal: true

class UpdateSyncIssuesDatesWithWorkItemDatesSources < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  include Gitlab::Database::SchemaHelpers

  enable_lock_retries!

  TRIGGER_FUNCTION_NAME = 'sync_issues_dates_with_work_item_dates_sources'

  def up
    create_trigger_function(TRIGGER_FUNCTION_NAME, replace: true) do
      <<~SQL
        UPDATE
          issues
        SET
          start_date = NEW.start_date,
          due_date = NEW.due_date
        WHERE
          issues.id = NEW.issue_id AND (
            issues.start_date <> NEW.start_date OR
            issues.due_date <> NEW.due_date
          );

        RETURN NULL;
      SQL
    end
  end

  def down
    drop_function(TRIGGER_FUNCTION_NAME)
  end
end
