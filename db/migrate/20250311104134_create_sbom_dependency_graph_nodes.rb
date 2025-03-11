# frozen_string_literal: true

class CreateSbomDependencyGraphNodes < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :sbom_dependency_graph_nodes do |t|
      t.bigint :ancestor_id, null: false
      t.bigint :descendant_id, null: false
      t.bigint :project_id, null: false
      t.bigint :organization_id, null: false

      t.index :ancestor_id
      t.index :descendant_id
      t.index :project_id
      t.index :organization_id
      t.timestamps_with_timezone null: false
    end
  end
end
