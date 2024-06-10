# frozen_string_literal: true

class RemoveCiRunnersConfigColumn < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    remove_column :ci_runners, :config
  end

  def down
    add_column :ci_runners, :config, :jsonb, default: {}, null: false
  end
end
