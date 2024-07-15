# frozen_string_literal: true

class SyncNamespaceSettingsSeatControlWithUserCap < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  disable_ddl_transaction!
  milestone '17.3'

  def up
    execute <<~SQL
      UPDATE namespace_settings SET seat_control = 1 WHERE new_user_signups_cap IS NOT NULL;
    SQL
  end

  def down
    # no-op
  end
end
