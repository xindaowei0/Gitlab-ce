# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class BackfillGitlabMemberDashboardPreference < Gitlab::Database::Migration[2.3]
  milestone '18.4'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class User < MigrationRecord
    self.table_name = 'users'
  end

  class Member < MigrationRecord
    self.table_name = 'members'
  end

  class Namespace < MigrationRecord
    self.table_name = 'namespaces'
    self.inheritance_column = :_type_disabled
  end

  def up
    return unless Gitlab.com?

    # Set dashboard to 0 (projects) for all GitLab employees
    # This replicates the exact logic of gitlab_employee? method:
    # - human? (user_type = 0)
    # - gitlab_com_member? (member of top-level 'gitlab-com' group)

    # Find all human users who are members of the gitlab-com group
    # Use the same constant as Gitlab::Com to avoid hardcoding the group name
    gitlab_com_namespace = Namespace.find_by(path: ::Gitlab::Com::GITLAB_COM_GROUP, parent_id: nil, type: 'Group')
    return unless gitlab_com_namespace

    gitlab_employee_ids = Member.where(
      source_id: gitlab_com_namespace.id,
      source_type: 'Namespace'
    ).pluck(:user_id)

    # Process users in batches to avoid long-running transactions
    users_to_update = User.where(
      id: gitlab_employee_ids,
      user_type: 0,
      state: 'active'
    ).where.not(dashboard: 0)

    users_to_update.each_batch(of: 1000) do |batch|
      batch.update_all(dashboard: 0)
    end
  end

  def down; end
end
