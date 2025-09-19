# frozen_string_literal: true

class ChangeProjectStudioEnabledDefaultToTrue < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  def up
    change_column_default :user_preferences, :project_studio_enabled, from: false, to: true
  end

  def down
    change_column_default :user_preferences, :project_studio_enabled, from: true, to: false
  end
end
