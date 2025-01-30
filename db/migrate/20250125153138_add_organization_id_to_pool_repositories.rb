# frozen_string_literal: true

class AddOrganizationIdToPoolRepositories < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  enable_lock_retries!

  DEFAULT_ORGANIZATION_ID = 1

  def change
    add_column :pool_repositories, :organization_id, :bigint, default: DEFAULT_ORGANIZATION_ID, null: false
  end
end
