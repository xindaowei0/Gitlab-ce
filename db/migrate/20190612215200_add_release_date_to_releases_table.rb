# frozen_string_literal: true

class AddReleaseDateToReleasesTable < ActiveRecord::Migration[5.1]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  disable_ddl_transaction!

  def up
    add_column(:releases, :release_date, :datetime)
    update_column_in_batches(:releases, :release_date, Arel.sql('created_at'))
    change_column_null(:releases, :release_date, false)
  end

  def down
    remove_column(:releases, :release_date)
  end
end
