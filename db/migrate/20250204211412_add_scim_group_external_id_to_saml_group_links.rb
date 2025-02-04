# frozen_string_literal: true

class AddScimGroupExternalIdToSamlGroupLinks < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  disable_ddl_transaction!

  INDEX_NAME = 'index_saml_group_links_on_scim_group_external_id'

  def up
    add_column :saml_group_links, :scim_group_external_id, :uuid
    add_concurrent_index :saml_group_links, :scim_group_external_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index :saml_group_links, :scim_group_external_id, name: INDEX_NAME
    remove_column :saml_group_links, :scim_group_external_id
  end
end
