# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveDefaultOrgFromRawUsageData < Gitlab::Database::Migration[2.2]
  # Configure the `gitlab_schema` to perform data manipulation (DML).
  # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
  milestone '17.4'
  disable_ddl_transaction!

  def change
    change_column_default :raw_usage_data, :organization_id, nil
  end
end
