# frozen_string_literal: true

class AddIndexForOrganizationIdToUserAgentDetails < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  disable_ddl_transaction!

  TABLE_NAME = :user_agent_details
  INDEX_NAME = 'index_user_agent_details_on_organization_id'

  def up
    add_concurrent_index TABLE_NAME, :organization_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name TABLE_NAME, INDEX_NAME
  end
end
