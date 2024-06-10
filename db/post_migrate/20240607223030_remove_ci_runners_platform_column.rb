# frozen_string_literal: true

class RemoveCiRunnersPlatformColumn < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    remove_column :ci_runners, :platform
  end

  def down
    add_column :ci_runners, :platform, :string
  end
end
