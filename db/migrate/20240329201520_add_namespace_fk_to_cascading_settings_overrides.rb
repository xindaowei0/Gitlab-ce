# frozen_string_literal: true

class AddNamespaceFkToCascadingSettingsOverrides < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '16.11'

  def up
    add_concurrent_foreign_key(:cascading_setting_overrides, :namespaces, column: :namespace_id)
  end

  def down
    remove_foreign_key_if_exists(:cascading_setting_overrides, column: :namespace_id)
  end
end
