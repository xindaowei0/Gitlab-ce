# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddUsageBillingNamespaceSetting < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  def change
    add_column :namespace_settings, :usage_billing, :jsonb, default: {}, null: false
  end
end
