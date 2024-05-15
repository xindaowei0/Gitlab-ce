# frozen_string_literal: true

class CreateAiFeatureSettings < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def change
    create_table :ai_feature_settings do |t|
      t.timestamps_with_timezone null: false
      t.integer :feature, null: false, limit: 2
      t.integer :provider, null: false, limit: 2
      t.references :ai_self_hosted_model, foreign_key: { on_delete: :nullify }, index: true, null: true
    end
  end
end
