# frozen_string_literal: true

class AddX509AuthorEmailColumn < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  # rubocop:disable Migration/AddLimitToTextColumns -- limit is added in a separate migration 20250425111203
  def up
    add_column :x509_commit_signatures, :author_email, :text
  end
  # rubocop:enable Migration/AddLimitToTextColumns

  def down
    remove_column :x509_commit_signatures, :author_email if column_exists?(:x509_commit_signatures, :author_email)
  end
end
