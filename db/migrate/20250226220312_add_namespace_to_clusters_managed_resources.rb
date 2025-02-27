# frozen_string_literal: true

class AddNamespaceToClustersManagedResources < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  def up
    with_lock_retries do
      add_column :clusters_managed_resources, :namespace, :text, if_not_exists: true
    end

    add_text_limit :clusters_managed_resources, :namespace, 63
  end

  def down
    with_lock_retries do
      remove_column :clusters_managed_resources, :namespace
    end
  end
end
