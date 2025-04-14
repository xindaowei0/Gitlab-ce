# frozen_string_literal: true

class AddColumnToIssues < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::Swapping

  milestone '17.11'

  # rubocop: disable Migration/PreventAddingColumns -- test
  def up
    add_column :issues, :my_col1, :bigint, default: 1, if_exists: true
    add_column :issues, :my_col2, :bigint, default: 1, if_exists: true
    swap_columns :issues, :my_col1, :my_col2
  end

  def down
    remove_column :issues, :my_col1
    remove_column :issues, :my_col2
  end
  # rubocop: enable Migration/PreventAddingColumns
end
