# frozen_string_literal: true

class AddBypassPlaceholderUserReassignmentConfirmationToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  def change
    add_column :application_settings, :bypass_placeholder_user_reassignment_confirmation, :boolean, default: false,
      null: false
  end
end
