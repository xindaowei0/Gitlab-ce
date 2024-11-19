# frozen_string_literal: true

class AddPagesDefaultDomainRedirectToProjectSettings < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    add_column :project_settings, :pages_default_domain_redirect, :text
    add_text_limit :project_settings, :pages_default_domain_redirect, 255
  end
end
