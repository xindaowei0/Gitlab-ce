# frozen_string_literal: true

class AddAuthorEmailToSshSignatures < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '18.0'

  def up
    add_column :ssh_signatures, :author_email, :text
    add_text_limit :ssh_signatures, :author_email, 255
  end

  def down
    remove_column :ssh_signatures, :author_email if column_exists?(:ssh_signatures, :author_email)
  end
end
