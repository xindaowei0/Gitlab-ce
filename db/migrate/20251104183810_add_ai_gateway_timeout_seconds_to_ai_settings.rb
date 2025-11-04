# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddAiGatewayTimeoutSecondsToAiSettings < Gitlab::Database::Migration[2.3]
  INDEX_NAME = 'index_ai_settings_on_ai_gateway_timeout_seconds'

  disable_ddl_transaction!

  milestone '18.6'

  def up
    add_column :ai_settings, :ai_gateway_timeout_seconds, :integer, default: 60, if_not_exists: true

    add_concurrent_index :ai_settings, :ai_gateway_timeout_seconds, name: INDEX_NAME
  end

  def down
    remove_concurrent_index :ai_settings, :ai_gateway_timeout_seconds, name: INDEX_NAME

    remove_column :ai_settings, :ai_gateway_timeout_seconds, if_exists: true
  end
end
