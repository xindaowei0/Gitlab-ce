# frozen_string_literal: true

class AddSyncWorkItemTypeDefinitionIdTriggerToIssues < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  include Gitlab::Database::SchemaHelpers

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  enable_lock_retries!

  ISSUES_TABLE = 'issues'
  WORK_ITEM_TYPES_TABLE = 'work_item_types'
  WORK_ITEM_TYPE_DEFINITIONS_TABLE = 'work_item_type_definitions'

  TRIGGER_FUNCTION_NAME = 'update_issue_work_item_type_definition_id_sync_event'
  TRIGGER_NAME = 'trigger_work_item_type_definition_id_sync_event_on_issue_update'

  def up
    create_trigger_function(TRIGGER_FUNCTION_NAME, replace: true) do
      <<~SQL
        SELECT "#{WORK_ITEM_TYPE_DEFINITIONS_TABLE}"."id"
        INTO NEW."work_item_type_definition_id"
        FROM "#{WORK_ITEM_TYPE_DEFINITIONS_TABLE}"
        INNER JOIN "#{WORK_ITEM_TYPES_TABLE}" ON "#{WORK_ITEM_TYPES_TABLE}"."base_type" = "#{WORK_ITEM_TYPE_DEFINITIONS_TABLE}"."base_type"
        WHERE "#{WORK_ITEM_TYPES_TABLE}"."id" = NEW."work_item_type_id";
        RETURN NEW;
      SQL
    end

    create_trigger(
      ISSUES_TABLE, TRIGGER_NAME, TRIGGER_FUNCTION_NAME, fires: 'BEFORE INSERT OR UPDATE of work_item_type_id'
    ) do
      <<~SQL
        WHEN (
          NEW.work_item_type_definition_id = 0
        )
      SQL
    end
  end

  def down
    drop_trigger(ISSUES_TABLE, TRIGGER_NAME)
    drop_function(TRIGGER_FUNCTION_NAME)
  end
end
