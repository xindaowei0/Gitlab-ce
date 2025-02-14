# frozen_string_literal: true

class CreateMergeRequestDashboardPreferences < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :merge_request_dashboard_preferences do |t|
      t.references :user, index: true, foreign_key: { to_table: :users, on_delete: :cascade }, null: false
      t.boolean :show_labels, default: false, null: false
    end
  end
end
