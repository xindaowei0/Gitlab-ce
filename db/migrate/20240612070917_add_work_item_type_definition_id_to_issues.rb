# frozen_string_literal: true

class AddWorkItemTypeDefinitionIdToIssues < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    add_column :issues, :work_item_type_definition_id, :bigint, null: false, default: 0
  end

  def down
    remove_column :work_item_types, :work_item_type_definition_id
  end
end
