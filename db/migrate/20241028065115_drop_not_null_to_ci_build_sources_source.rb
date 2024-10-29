# frozen_string_literal: true

class DropNotNullToCiBuildSourcesSource < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  TABLE_NAME = :p_ci_build_sources
  COLUMN_NAME = :source

  def up
    remove_not_null_constraint(TABLE_NAME, COLUMN_NAME)
  end

  def down
    add_not_null_constraint(TABLE_NAME, COLUMN_NAME, validate: false)
  end
end
