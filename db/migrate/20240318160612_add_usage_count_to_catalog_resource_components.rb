# frozen_string_literal: true

class AddUsageCountToCatalogResourceComponents < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  def change
    add_column :catalog_resource_components, :last_30_day_usage_count, :integer, null: false, default: 0
  end
end
