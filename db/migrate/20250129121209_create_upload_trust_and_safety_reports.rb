# frozen_string_literal: true

class CreateUploadTrustAndSafetyReports < Gitlab::Database::Migration[2.3]
  milestone '18.9'

  def change
    create_table :upload_trust_and_safety_reports do |t|
      t.references :upload, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.timestamps_with_timezone null: false

      t.boolean :nsfw_flagged, null: false, default: false
      t.float :score_neutral
      t.float :score_drawings
      t.float :score_hentai
      t.float :score_porn
      t.float :score_sexy
      t.text :scan_error, limit: 1000

      t.index :nsfw_flagged, where: 'nsfw_flagged = true', name: 'index_upload_t_and_s_reports_on_nsfw_flagged'
    end
  end
end
