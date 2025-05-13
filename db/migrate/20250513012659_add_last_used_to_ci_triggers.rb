# frozen_string_literal: true

class AddLastUsedToCiTriggers < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    add_column :ci_triggers, :last_used, :timestamptz
  end
end
