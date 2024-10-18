# frozen_string_literal: true

class AddInstanceIntegrationFkToWebHooks < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def up
    add_column :web_hooks, :instance_integration_id, :bigint
  end

  def down
    remove_column :web_hooks, :instance_integration_id, if_exists: true
  end
end
