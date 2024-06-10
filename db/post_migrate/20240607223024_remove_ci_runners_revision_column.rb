# frozen_string_literal: true

class RemoveCiRunnersRevisionColumn < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.1'

  def up
    remove_column :ci_runners, :revision
  end

  def down
    add_column :ci_runners, :revision, :string
  end
end
