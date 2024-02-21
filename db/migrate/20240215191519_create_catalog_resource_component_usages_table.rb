# frozen_string_literal: true

class CreateCatalogResourceComponentUsagesTable < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  def change
    create_table :catalog_resource_component_usages do |t|
      t.bigint :component_id, null: false, index: true
      t.bigint :catalog_resource_id, null: false, index: true
      t.bigint :project_id, null: false, index: true
      t.bigint :user_id, null: false, index: true

      t.datetime_with_timezone :included_at, null: false, default: -> { 'NOW()' }
    end
  end
end
