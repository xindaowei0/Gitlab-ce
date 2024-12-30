# frozen_string_literal: true

class RenamePagesDefaultDomainRedirectToPagesPrimaryDomain < Gitlab::Database::Migration[2.2]
  milestone '17.8'
  disable_ddl_transaction!

  def change
    rename_column :project_settings, :pages_default_domain_redirect, :pages_primary_domain
    add_text_limit :project_settings, :pages_primary_domain, 255
  end
end
