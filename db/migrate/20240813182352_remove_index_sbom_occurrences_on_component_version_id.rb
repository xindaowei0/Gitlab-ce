# frozen_string_literal: true

class RemoveIndexSbomOccurrencesOnComponentVersionId < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  disable_ddl_transaction!

  def change
    remove_concurrent_index_by_name :sbom_occurrences, 'index_sbom_occurrences_on_component_version_id'
  end
end
