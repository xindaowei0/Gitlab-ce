# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddMemberRoleIdToProjectAuthorization < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  enable_lock_retries!

  def change
    add_column :project_authorizations, :member_role_id, :bigint
  end
end
