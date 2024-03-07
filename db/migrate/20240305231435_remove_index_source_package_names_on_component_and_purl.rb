# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveIndexSourcePackageNamesOnComponentAndPurl < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '16.10'

  INDEX = 'index_source_package_names_on_component_and_purl'

  def up
    remove_concurrent_index_by_name :sbom_components, name: INDEX
  end

  def down
    # no-op
    # Should not rebuild index since it was never used.
    # See https://gitlab.com/gitlab-org/gitlab/-/issues/435733
  end
end
