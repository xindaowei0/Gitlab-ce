# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddRequireReauthenticationToApprove < Gitlab::Database::Migration[2.2]
  # comments:
  disable_ddl_transaction!

  milestone '16.10'

  COLUMN_NAME = 'require_reauthentication_to_approve'
  TABLES = %i[project_settings group_merge_request_approval_settings].freeze

  def up
    with_lock_retries do
      add_column TABLES[0], COLUMN_NAME, :boolean
    end

    with_lock_retries do
      add_column TABLES[1], COLUMN_NAME, :boolean, default: false, null: false
    end
  end

  def down
    TABLES.each do |table|
      remove_column table, COLUMN_NAME if column_exists?(table, COLUMN_NAME)
    end
  end
end
