# frozen_string_literal: true

class UserDetailsHasMany < Gitlab::Database::Migration[2.3]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  disable_ddl_transaction!

  milestone '18.0'

  def up
    remove_concurrent_index :user_details, :user_id # rubocop:disable Migration/ReferToIndexByName -- index was created without explicit naming
  end

  def down
    add_concurrent_index :user_details, :user_id
  end
end
