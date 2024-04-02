# frozen_string_literal: true

class AddNotNullOnProjectOrganizationId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.11'

  def up
    add_not_null_constraint :projects, :organization_id, validate: false
  end

  def down
    remove_not_null_constraint :projects, :organization_id
  end
end
