# frozen_string_literal: true

class AddComponentVersionToSbomOccurrences < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.11'

  def up
    with_lock_retries do
      # rubocop:disable Migration/PreventAddingColumns -- large tables column need for filtering
      add_column :sbom_occurrences, :component_version, :text, null: true, if_not_exists: true
      # rubocop:enable Migration/PreventAddingColumns
    end

    add_text_limit :sbom_occurrences, :component_version, 255
  end

  def down
    with_lock_retries do
      remove_column :sbom_occurrences, :component_version, if_exists: true
    end
  end
end
