# frozen_string_literal: true

class CreateTriggerToWebHookLogs < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::SchemaHelpers

  milestone '17.7'

  TABLE_NAME = 'web_hook_logs'
  NEW_TABLE_NAME = 'web_hook_logs_daily'
  TRIGGER_FUNCTION_NAME = 'table_sync_web_hook_logs'
  TRIGGER_NAME = 'trigger_table_sync_web_hook_logs'

  def up
    create_trigger_function(TRIGGER_FUNCTION_NAME, replace: true) do
      <<~SQL
        IF (TG_OP = 'DELETE') THEN
          DELETE FROM #{NEW_TABLE_NAME} where "id" = OLD."id" AND "created_at" = OLD."created_at";
        ELSIF (TG_OP = 'UPDATE') THEN
          UPDATE #{NEW_TABLE_NAME}
          SET "web_hook_id" = NEW."web_hook_id",
            "trigger" = NEW."trigger",
            "url" = NEW."url",
            "request_headers" = NEW."request_headers",
            "request_data" = NEW."request_data",
            "response_headers" = NEW."response_headers",
            "response_body" = NEW."response_body",
            "response_status" = NEW."response_status",
            "execution_duration" = NEW."execution_duration",
            "internal_error_message" = NEW."internal_error_message",
            "updated_at" = NEW."updated_at",
            "url_hash" = NEW."url_hash"
          WHERE #{NEW_TABLE_NAME}."id" = NEW."id" AND #{NEW_TABLE_NAME}."created_at" = NEW."created_at";
        ELSIF (TG_OP = 'INSERT') THEN
          INSERT INTO #{NEW_TABLE_NAME} ("web_hook_id",
            "trigger",
            "url",
            "request_headers",
            "request_data",
            "response_headers",
            "response_body",
            "response_status",
            "execution_duration",
            "internal_error_message",
            "updated_at",
            "url_hash",
            "id",
            "created_at")
          VALUES (NEW."web_hook_id",
            NEW."trigger",
            NEW."url",
            NEW."request_headers",
            NEW."request_data",
            NEW."response_headers",
            NEW."response_body",
            NEW."response_status",
            NEW."execution_duration",
            NEW."internal_error_message",
            NEW."updated_at",
            NEW."url_hash",
            NEW."id",
            NEW."created_at");
        END IF;
        RETURN NULL;
      SQL
    end

    create_trigger(
      TABLE_NAME,
      TRIGGER_NAME,
      TRIGGER_FUNCTION_NAME,
      fires: "AFTER INSERT OR DELETE OR UPDATE"
    )
  end

  def down
    drop_trigger(TABLE_NAME, TRIGGER_NAME)
    drop_function(TRIGGER_FUNCTION_NAME)
  end
end
