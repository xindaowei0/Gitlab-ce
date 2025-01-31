# frozen_string_literal: true

class CreateTriggerToCopyWebHooksToSystemHooks < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def up
    execute <<-SQL
      CREATE OR REPLACE FUNCTION copy_web_hooks_to_system_hooks()
      RETURNS TRIGGER AS $BODY$
      BEGIN
        IF TG_OP = 'INSERT' AND NEW.type = 'SystemHook' AND NEW.system_hook_id IS NULL THEN
          INSERT INTO system_hooks (
             web_hook_id, created_at, updated_at, disabled_until, recent_failures, backoff_count,
             branch_filter_strategy, push_events, merge_requests_events, tag_push_events, enable_ssl_verification,
             repository_update_events, push_events_branch_filter, name, description, custom_webhook_template,
             encrypted_token, encrypted_token_iv, encrypted_url, encrypted_url_iv, encrypted_url_variables,
             encrypted_url_variables_iv, encrypted_custom_headers, encrypted_custom_headers_iv
          )
          VALUES (
             NEW.id, NEW.created_at, NEW.updated_at, NEW.disabled_until, NEW.recent_failures, NEW.backoff_count,
             NEW.branch_filter_strategy, NEW.push_events, NEW.merge_requests_events, NEW.tag_push_events, NEW.enable_ssl_verification,
             NEW.repository_update_events, NEW.push_events_branch_filter, NEW.name, NEW.description, NEW.custom_webhook_template,
             decode(NEW.encrypted_token, 'base64'), decode(NEW.encrypted_token_iv, 'base64'),
             decode(NEW.encrypted_url, 'base64'), decode(NEW.encrypted_url_iv, 'base64'),
             NEW.encrypted_url_variables, NEW.encrypted_url_variables_iv, NEW.encrypted_custom_headers,
             NEW.encrypted_custom_headers_iv
          );
        ELSIF TG_OP = 'UPDATE' AND NEW.type = 'SystemHook' AND OLD.* IS DISTINCT FROM NEW.* THEN
          UPDATE system_hooks
          SET
             created_at = NEW.created_at, updated_at = NEW.updated_at, disabled_until = NEW.disabled_until,
             recent_failures = NEW.recent_failures, backoff_count = NEW.backoff_count,
             branch_filter_strategy = NEW.branch_filter_strategy, push_events = NEW.push_events,
             merge_requests_events = NEW.merge_requests_events, tag_push_events = NEW.tag_push_events,
             enable_ssl_verification = NEW.enable_ssl_verification, repository_update_events = NEW.repository_update_events,
             push_events_branch_filter = NEW.push_events_branch_filter, name = NEW.name,
             description = NEW.description, custom_webhook_template = NEW.custom_webhook_template,
             encrypted_token = decode(NEW.encrypted_token, 'base64'),
             encrypted_token_iv = decode(NEW.encrypted_token_iv, 'base64'),
             encrypted_url = decode(NEW.encrypted_url, 'base64'),
             encrypted_url_iv = decode(NEW.encrypted_url_iv, 'base64'),
             encrypted_url_variables = NEW.encrypted_url_variables,
             encrypted_url_variables_iv = NEW.encrypted_url_variables_iv,
             encrypted_custom_headers = NEW.encrypted_custom_headers,
             encrypted_custom_headers_iv = NEW.encrypted_custom_headers_iv
           WHERE system_hooks.web_hook_id = NEW.id OR NEW.system_hook_id = system_hooks.id;
        ELSIF TG_OP = 'DELETE' THEN
          DELETE FROM system_hooks WHERE system_hooks.web_hook_id = OLD.id OR OLD.system_hook_id = system_hooks.id;
       END IF;
       RETURN NEW;
      END;
      $BODY$ LANGUAGE 'plpgsql';

      -- Create the trigger
      CREATE TRIGGER trigger_copy_web_hooks_to_system_hooks
      AFTER INSERT OR UPDATE OR DELETE ON web_hooks
      FOR EACH ROW
      EXECUTE FUNCTION copy_web_hooks_to_system_hooks();
    SQL
  end

  def down
    execute <<-SQL
      DROP TRIGGER IF EXISTS trigger_copy_web_hooks_to_system_hooks ON web_hooks;
      DROP FUNCTION IF EXISTS copy_web_hooks_to_system_hooks();
    SQL
  end
end
