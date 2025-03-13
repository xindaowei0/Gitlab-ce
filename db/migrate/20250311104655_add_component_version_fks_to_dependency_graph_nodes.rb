# frozen_string_literal: true

class AddComponentVersionFksToDependencyGraphNodes < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  def up
    add_concurrent_foreign_key :sbom_dependency_graph_nodes, :sbom_component_versions, column: :ancestor_id,
      on_delete: :cascade
    add_concurrent_foreign_key :sbom_dependency_graph_nodes, :sbom_component_versions, column: :descendant_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :sbom_dependency_graph_nodes, column: :ancestor_id
      remove_foreign_key :sbom_dependency_graph_nodes, column: :descendant_id
    end
  end
end
