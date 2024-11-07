# frozen_string_literal: true

class ChangeNamespaceSettingTokenExpiryNotifyInheritedDefault < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  # rubocop:disable Migration/ChangeColumnNullOnHighTrafficTable -- since the column is defined NOT NULL
  # without a named constraint, calling remove_not_null_constraint here doesn't work
  # it tries to locate a constrain called check_<hashed name> and doesn't find it
  def up
    change_column_null :namespace_settings, :token_expiry_notify_inherited, true
    change_column_default :namespace_settings, :token_expiry_notify_inherited, from: true, to: nil
  end

  def down
    change_column_default :namespace_settings, :token_expiry_notify_inherited, from: nil, to: true
    change_column_null :namespace_settings, :token_expiry_notify_inherited, false
  end
  # rubocop:enable Migration/ChangeColumnNullOnHighTrafficTable
end
