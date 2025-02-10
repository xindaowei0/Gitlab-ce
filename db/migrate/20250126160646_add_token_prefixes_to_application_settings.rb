# frozen_string_literal: true

class AddTokenPrefixesToApplicationSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.9'

  CONSTRAINT_NAME = 'check_application_settings_token_prefixes_is_hash'

  def up
    add_column :application_settings, :token_prefixes, :jsonb, default: {}, null: false

    add_check_constraint(
      :application_settings,
      "(jsonb_typeof(token_prefixes) = 'object')",
      CONSTRAINT_NAME
    )
  end

  def down
    remove_check_constraint :application_settings, CONSTRAINT_NAME
    remove_column :application_settings, :token_prefixes, it_exists: true
  end
end
