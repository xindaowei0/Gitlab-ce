# frozen_string_literal: true

# See http://doc.gitlab.com/ce/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class FixPoolRepositorySourceProjectId < ActiveRecord::Migration[5.1]
  include Gitlab::Database::MigrationHelpers

  # Set this constant to true if this migration requires downtime.
  DOWNTIME = false

  def up
    execute "update pool_repositories set source_project_id = (select min(id) from projects where pool_repository_id = pool_repositories.id) where pool_repositories.source_project_id is null"
  end

  def down
    # nothing to do here
  end
end
