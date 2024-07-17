# frozen_string_literal: true

class AddDuoWorkflowOauthApplicationToSettings < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    add_column :application_settings, :duo_workflow_oauth_application_id, :int, null: true
  end
end
