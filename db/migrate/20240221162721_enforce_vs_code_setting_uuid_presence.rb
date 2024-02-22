# frozen_string_literal: true

class EnforceVsCodeSettingUuidPresence < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '16.10'

  def up
    add_not_null_constraint :vs_code_settings, :uuid
  end

  def down
    remove_not_null_constraint :vs_code_settings, :uuid
  end
end
