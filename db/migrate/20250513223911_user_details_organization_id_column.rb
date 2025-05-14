# frozen_string_literal: true

class UserDetailsOrganizationIdColumn < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def change
    add_column :user_details, :organization_id, :bigint
  end
end
