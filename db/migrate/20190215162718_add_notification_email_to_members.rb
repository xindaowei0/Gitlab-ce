# frozen_string_literal: true

class AddNotificationEmailToMembers < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  def change
    add_column :members, :notification_email, :string
  end
end
