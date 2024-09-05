# frozen_string_literal: true

class AddPersonalNamespaceIdToEvents2 < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def up
    return if column_exists?(:events, :personal_namespace_id)

    with_lock_retries(raise_on_exhaustion: true) do
      add_column :events, :personal_namespace_id, :bigint
    end
  end

  def down
    return unless column_exists?(:events, :personal_namespace_id)

    with_lock_retries(raise_on_exhaustion: true) do
      remove_column :events, :personal_namespace_id
    end
  end
end
