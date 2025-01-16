# frozen_string_literal: true

class CreateClustersManagedResources < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :clusters_managed_resources do |t|
      t.references :build, index: true, null: false
      t.references :project, index: false
      t.references :environment, index: false
      t.integer :status, default: 0, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
