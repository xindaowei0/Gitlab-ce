# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AssignOrganizationToPlaceholderUsers < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  milestone '18.1'

  class User < MigrationRecord
    self.table_name = 'users'
  end

  class OrganizationUser < MigrationRecord
    self.table_name = 'organization_users'
  end

  def up
    User.reset_column_information
    OrganizationUser.reset_column_information

    placeholder_users = User
      .joins('LEFT JOIN organization_users ON users.id = organization_users.user_id')
      .where(user_type: HasUserType::USER_TYPES[:placeholder])
      .where('users.created_at > ?', Date.new(2025, 2, 1))
      .where(organization_users: { id: nil })

    placeholder_users.find_in_batches do |batch|
      records = batch.map do |user|
        {
          user_id: user.id,
          organization_id: 1,
          access_level: Gitlab::Access::GUEST,
          created_at: Time.zone.now,
          updated_at: Time.zone.now
        }
      end

      OrganizationUser.upsert_all(records) if records.any?
    end
  end

  def down
    # no-op
  end
end
