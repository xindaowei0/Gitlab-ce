# frozen_string_literal: true

class ValidateNamespacesParentIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  FK_NAME = :fk_7f813d8c90

  def up
    validate_foreign_key :namespaces, :parent_id, name: FK_NAME
  end

  def down
    # Can be safely a no-op if we don't roll back the inconsistent data.
  end
end
