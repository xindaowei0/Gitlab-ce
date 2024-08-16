# frozen_string_literal: true

class AddOrganizationIdIndexOnTopics < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  INDEX = 'index_topics_on_organization_id'

  def up
    add_concurrent_index :topics, :organization_id, name: INDEX
  end

  def down
    remove_concurrent_index_by_name :topics, name: INDEX
  end
end
