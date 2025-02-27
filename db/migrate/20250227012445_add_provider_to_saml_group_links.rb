# frozen_string_literal: true

class AddProviderToSamlGroupLinks < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  INDEX_NAME = 'index_saml_group_links_on_group_id_name_provider'

  def up
    add_column :saml_group_links, :provider, :text, null: true
    add_text_limit :saml_group_links, :provider, 255
    add_concurrent_index :saml_group_links, [:group_id, :saml_group_name, :provider], unique: true, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :saml_group_links, INDEX_NAME
    remove_column :saml_group_links, :provider
  end
end
