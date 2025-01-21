# frozen_string_literal: true

class CreateAiUserMetricsTable < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :ai_user_metrics, id: false do |t|
      t.belongs_to :user, primary_key: true, null: false, index: false
      t.date :last_duo_activity_on, null: false
      t.references :personal_namespace, null: false, foreign_key: { to_table: :namespaces, on_delete: :cascade }
    end

    drop_sequence(:ai_user_metrics, :user_id, "ai_user_metrics_user_id_seq")
  end
end
