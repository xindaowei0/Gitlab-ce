# frozen_string_literal: true

class AddTempWorkItemTypeIdToIssues < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    add_column :issues, :temp_work_item_type_id, :bigint
  end
end
