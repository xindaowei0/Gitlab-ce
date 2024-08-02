# frozen_string_literal: true

class RemoveSignInTextHtmlAndHelpPageTextHtml < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def up
    remove_column :application_settings, :sign_in_text_html
    remove_column :application_settings, :help_text_html
  end

  def down
    add_column :application_settings, :sign_in_text_html, :text
    add_column :application_settings, :help_text_html, :text
  end
end
