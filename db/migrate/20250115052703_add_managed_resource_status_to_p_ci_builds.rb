# frozen_string_literal: true

class AddManagedResourceStatusToPCiBuilds < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    # rubocop:disable Migration/PreventAddingColumns -- Needs to be added to p_ci_builds
    add_column :p_ci_builds, :managed_resource_status, :integer, default: 0, null: false
    # rubocop:enable Migration/PreventAddingColumns
  end
end
