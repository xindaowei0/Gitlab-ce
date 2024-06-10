# frozen_string_literal: true

class RemoveCiRunnersArchitectureColumn < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    remove_column :ci_runners, :architecture
  end

  def down
    add_column :ci_runners, :architecture, :string
  end
end
