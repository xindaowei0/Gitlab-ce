# frozen_string_literal: true

class AddReassignmentErrorToImportSourceUser < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction! # For `add_text_limit`

  def change
    add_column :import_source_users, :reassignment_error, :text
    add_text_limit :import_source_users, :reassignment_error, 255
  end
end
