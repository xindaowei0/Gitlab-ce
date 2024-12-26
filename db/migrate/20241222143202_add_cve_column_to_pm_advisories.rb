# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddCveColumnToPmAdvisories < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.8'

  def up
    add_column :pm_advisories, :cve, :text, null: true
    add_text_limit :pm_advisories, :cve, 24
  end

  def down
    remove_column :pm_advisories, :cve
    remove_text_limit :pm_advisories, :cve
  end
end
