# frozen_string_literal: true

class AddAuthorEmailToGpgSignatures < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  # rubocop:disable Migration/AddLimitToTextColumns -- limit is added in a separate migration 20250430091624
  def up
    add_column :gpg_signatures, :author_email, :text
  end
  # rubocop:enable Migration/AddLimitToTextColumns

  def down
    remove_text_limit :gpg_signatures, :author_email if column_exists?(:gpg_signatures, :author_email)
  end
end
