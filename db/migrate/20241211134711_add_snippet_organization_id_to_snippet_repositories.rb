# frozen_string_literal: true

class AddSnippetOrganizationIdToSnippetRepositories < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :snippet_repositories, :snippet_organization_id, :bigint
  end
end
