# frozen_string_literal: true

class BackfillAlertManagementAlertUserMentionsForBigintConversion < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  TABLE_NAME = :alert_management_alert_user_mentions
  COLUMNS = %i[mentioned_groups_ids mentioned_projects_ids mentioned_users_ids]

  def up
    backfill_conversion_of_integer_to_bigint(TABLE_NAME, COLUMNS, primary_key: :id)
  end

  def down
    revert_backfill_conversion_of_integer_to_bigint(TABLE_NAME, COLUMNS)
  end
end
