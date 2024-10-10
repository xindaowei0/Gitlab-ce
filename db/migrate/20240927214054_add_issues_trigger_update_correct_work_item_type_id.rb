# frozen_string_literal: true

class AddIssuesTriggerUpdateCorrectWorkItemTypeId < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  include Gitlab::Database::SchemaHelpers

  ISSUES_TABLE = 'issues'
  WORK_ITEM_TYPES_TABLE = 'work_item_types'

  TRIGGER_FUNCTION_NAME = 'update_issue_correct_work_item_type_id_where_missing'
  TRIGGER_NAME = 'trigger_correct_work_item_type_id_on_update_for_all_rows'

  def up
    create_trigger_function(TRIGGER_FUNCTION_NAME, replace: true) do
      <<~SQL
        if OLD.correct_work_item_type_id = 0 then
          SELECT "correct_id"
          INTO NEW."correct_work_item_type_id"
          FROM "#{WORK_ITEM_TYPES_TABLE}"
          WHERE "#{WORK_ITEM_TYPES_TABLE}"."id" = NEW."work_item_type_id";
        end if;
        RETURN NEW;
      SQL
    end

    create_trigger(
      ISSUES_TABLE, TRIGGER_NAME, TRIGGER_FUNCTION_NAME, fires: 'BEFORE UPDATE'
    )
  end

  def down
    drop_trigger(ISSUES_TABLE, TRIGGER_NAME)
    drop_function(TRIGGER_FUNCTION_NAME)
  end
end
