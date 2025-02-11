# frozen_string_literal: true

class AddOrganizationIdToPoolRepositories < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  enable_lock_retries!

  def change
    add_column :pool_repositories, :organization_id, :bigint, null: true
  end
end
