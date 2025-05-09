# frozen_string_literal: true

class AddX509AuthorEmailLimit < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_text_limit :x509_commit_signatures, :author_email, 255
  end

  def down
    remove_text_limit :x509_commit_signatures, :author_email
  end
end
