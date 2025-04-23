# frozen_string_literal: true

class AddNameAndDescriptionToMavenVregTables < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '18.0'

  REGISTRIES_TABLE = :virtual_registries_packages_maven_registries
  UPSTREAMS_TABLE = :virtual_registries_packages_maven_upstreams

  def up
    with_lock_retries do
      add_column REGISTRIES_TABLE, :name, :text, if_not_exists: true, null: false, default: ''
      add_column REGISTRIES_TABLE, :description, :text, if_not_exists: true
      add_column UPSTREAMS_TABLE, :name, :text, if_not_exists: true, null: false, default: ''
      add_column UPSTREAMS_TABLE, :description, :text, if_not_exists: true
    end

    add_text_limit REGISTRIES_TABLE, :name, 255
    add_text_limit REGISTRIES_TABLE, :description, 1024
    add_text_limit UPSTREAMS_TABLE, :name, 255
    add_text_limit UPSTREAMS_TABLE, :description, 1024
  end

  def down
    with_lock_retries do
      remove_column REGISTRIES_TABLE, :name, if_exists: true
      remove_column REGISTRIES_TABLE, :description, if_exists: true
      remove_column UPSTREAMS_TABLE, :name, if_exists: true
      remove_column UPSTREAMS_TABLE, :description, if_exists: true
    end
  end
end
