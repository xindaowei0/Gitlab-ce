# frozen_string_literal: true

class ChangeAutoStopSettingDefaultToOne < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    change_column_default :environments, :auto_stop_setting, from: 0, to: 1
  end
end
