# frozen_string_literal: true

class AddCustomPayloadTemplateToWebHook < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '16.9'

  def change
    # rubocop:disable Migration/AddLimitToTextColumns -- limit is added in 20240124181407
    add_column :web_hooks, :custom_payload_template, :text, null: true
    # rubocop:enable Migration/AddLimitToTextColumns
  end
end
