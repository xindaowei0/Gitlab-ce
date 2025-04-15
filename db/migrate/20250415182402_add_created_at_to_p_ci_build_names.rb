# frozen_string_literal: true

class AddCreatedAtToPCiBuildNames < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  def up
    add_column :p_ci_build_names, :created_at, :datetime_with_timezone, null: false, default: '1970-01-01'
  end

  def down
    remove_column :p_ci_build_names, :created_at
  end
end
