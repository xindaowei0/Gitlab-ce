# frozen_string_literal: true

class AddTextLimitToWebHooksCustomPayloadTemplate < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.9'

  def up
    add_text_limit :web_hooks, :custom_payload_template, 4096
  end

  def down
    remove_text_limit :web_hooks, :custom_payload_template
  end
end
