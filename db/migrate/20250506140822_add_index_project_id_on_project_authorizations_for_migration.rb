# frozen_string_literal: true

class AddIndexProjectIdOnProjectAuthorizationsForMigration < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def change
    add_index :project_authorizations_for_migration, :project_id # rubocop:disable Migration/AddIndex -- table is empty
  end
end
