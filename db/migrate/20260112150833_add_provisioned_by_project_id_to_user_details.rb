# frozen_string_literal: true

class AddProvisionedByProjectIdToUserDetails < Gitlab::Database::Migration[2.3]
  milestone '18.9'
  disable_ddl_transaction!

  INDEX_NAME = 'index_user_details_on_provisioned_by_project_id'

  def up
    add_column :user_details, :provisioned_by_project_id, :bigint
    add_concurrent_index :user_details, :provisioned_by_project_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :user_details, name: INDEX_NAME
    remove_column :user_details, :provisioned_by_project_id
  end
end
