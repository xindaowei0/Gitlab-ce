# frozen_string_literal: true

class AddNotNullToNotesOnNamespaceId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.3'

  def up
    add_not_null_constraint :notes, :namespace_id
  end

  def down
    remove_not_null_constraint :notes, :namespace_id
  end
end
