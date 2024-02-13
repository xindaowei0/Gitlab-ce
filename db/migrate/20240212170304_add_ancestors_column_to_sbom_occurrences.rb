# frozen_string_literal: true

class AddAncestorsColumnToSbomOccurrences < Gitlab::Database::Migration[2.2]
  milestone '16.9'

  enable_lock_retries!

  def up
    add_column :sbom_occurrences, :ancestors, :jsonb, default: []
  end

  def down
    remove_column :sbom_occurrences, :ancestors
  end
end
