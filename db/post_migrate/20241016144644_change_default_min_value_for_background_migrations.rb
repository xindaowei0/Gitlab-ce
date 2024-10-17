# frozen_string_literal: true

class ChangeDefaultMinValueForBackgroundMigrations < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    change_column_default :batched_background_migrations, :min_value, nil
  end
end
