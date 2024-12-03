# frozen_string_literal: true

class FixUpdateIssueCorrectWorkItemTypeIdSyncEventFunction < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::SchemaHelpers

  milestone '17.7'

  ISSUES_TABLE = 'issues'
  WORK_ITEM_TYPES_TABLE = 'work_item_types'
  TRIGGER_FUNCTION_NAME = 'update_issue_correct_work_item_type_id_sync_event'

  def up
    create_trigger_function(TRIGGER_FUNCTION_NAME, replace: true) do
      <<~SQL
        if NEW."work_item_type_id" IS NOT NULL
        AND (
          NEW."correct_work_item_type_id" = OLD."correct_work_item_type_id"
          OR OLD."correct_work_item_type_id" IS NULL
        ) then
        SELECT
          "correct_id" INTO NEW."correct_work_item_type_id"
        FROM
          "#{WORK_ITEM_TYPES_TABLE}"
        WHERE
          "#{WORK_ITEM_TYPES_TABLE}"."id" = NEW."work_item_type_id";

        end if;

        RETURN NEW;
      SQL
    end
  end

  def down
    # This is the old version of the function
    create_trigger_function(TRIGGER_FUNCTION_NAME, replace: true) do
      <<~SQL
        SELECT "correct_id"
        INTO NEW."correct_work_item_type_id"
        FROM "#{WORK_ITEM_TYPES_TABLE}"
        WHERE "#{WORK_ITEM_TYPES_TABLE}"."id" = NEW."work_item_type_id";
        RETURN NEW;
      SQL
    end
  end
end
