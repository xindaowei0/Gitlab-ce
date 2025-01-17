# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddExtendedGratExpiryWebhookExecuteToNamespaceSettings < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '17.8'

  def change
    add_column :namespace_settings, :extended_grat_expiry_webhooks_execute, :boolean, default: false, null: false
  end
end
