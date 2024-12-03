# frozen_string_literal: true

# TODO(Q): We can remove this when we merge upstream as this column would never have been created?
class MigrateAmazonQSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.7'

  def up
    Gitlab::Database::QueryAnalyzers::RestrictAllowedSchemas.with_suppressed do
      execute <<~SQL
        DO $$
        BEGIN
          IF EXISTS (
            SELECT 1
            FROM pg_attribute
            WHERE attrelid = 'application_settings'::regclass
              AND attname = 'duo'
              AND NOT attisdropped
          ) THEN
            UPDATE ai_settings
            SET
              amazon_q_oauth_application_id = (SELECT duo->>'duo_amazon_q_oauth_application_id' FROM application_settings)::bigint,
              amazon_q_service_account_user_id = (SELECT duo->>'duo_amazon_q_service_account_user_id' FROM application_settings)::bigint,
              amazon_q_ready = (SELECT duo->>'duo_amazon_q_ready' FROM application_settings)::boolean,
              amazon_q_role_arn = (SELECT duo->>'duo_amazon_q_role_arn' FROM application_settings);
          END IF;
        END $$;
      SQL
    rescue # rubocop:disable Style/RescueStandardError -- This will fail outside of the main database as the ai_settings table will be read-only
    end

    with_lock_retries { remove_column :application_settings, :duo, if_exists: true } # rubocop:disable Migration/RemoveColumn -- This is only temporary
  end

  def down
    with_lock_retries do
      add_column :application_settings, :duo, :jsonb, default: {}, null: true
    end

    add_check_constraint(
      :application_settings,
      "(jsonb_typeof(duo) = 'object')",
      'check_application_settings_duo_is_hash'
    )
  end
end
