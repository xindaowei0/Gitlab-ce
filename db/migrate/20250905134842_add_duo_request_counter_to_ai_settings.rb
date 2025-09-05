# frozen_string_literal: true

class AddDuoRequestCounterToAiSettings < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.4'
  def up
    return if column_exists?(:ai_settings, :duo_agent_platform_request_count)

    add_column :ai_settings, :duo_agent_platform_request_count, :integer, default: 0, null: false
  end

  def down
    remove_column :ai_settings, :duo_agent_platform_request_count if column_exists?(:ai_settings,
      :duo_agent_platform_request_count)
  end
end
