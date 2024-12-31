# frozen_string_literal: true

class RenamePagesDefaultDomainRedirectToPagesPrimaryDomain < Gitlab::Database::Migration[2.2]
  milestone '17.8'
  disable_ddl_transaction!

  CONSTRAINT_NAME = 'check_999e5f0aaa'

  def up
    rename_column_concurrently :project_settings, :pages_default_domain_redirect, :pages_primary_domain
    remove_check_constraint :project_settings, CONSTRAINT_NAME
    add_check_constraint(:project_settings, 'char_length(pages_primary_domain) <= 255', CONSTRAINT_NAME)
  end

  def down
    undo_rename_column_concurrently :project_settings, :pages_default_domain_redirect, :pages_primary_domain
    remove_check_constraint :project_settings, CONSTRAINT_NAME
    add_check_constraint(:project_settings, 'char_length(pages_default_domain_redirect) <= 255', CONSTRAINT_NAME)
  end
end
