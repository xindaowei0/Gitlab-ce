# frozen_string_literal: true

class InitializeConversionOfAlertManagementAlertUserMentionsToBigint < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  disable_ddl_transaction!

  TABLE_NAME = :alert_management_alert_user_mentions
  COLUMNS = %i[mentioned_groups_ids mentioned_projects_ids mentioned_users_ids]

  def up
    initialize_conversion_of_integer_to_bigint(TABLE_NAME, COLUMNS, primary_key: :id)
  end

  def down
    revert_initialize_conversion_of_integer_to_bigint(TABLE_NAME, COLUMNS)
  end
end
