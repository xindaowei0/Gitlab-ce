# frozen_string_literal: true

class UpdateNamespaceSettingTokenExpiryNotifyInherited < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.6'

  # this column cannot be modified by users until pat_expiry_inherited_members_notification is enabled
  def up
    update_column_in_batches(
      :namespace_settings,
      :token_expiry_notify_inherited,
      nil,
      batch_column_name: :namespace_id
    )
  end

  def down
    # noop
  end
end
