# frozen_string_literal: true

class AddWorkItemTypesFixedColumn < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    add_column :work_item_types, :fixed, :boolean, default: false
  end
end
