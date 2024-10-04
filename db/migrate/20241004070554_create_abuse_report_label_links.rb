# frozen_string_literal: true

class CreateAbuseReportLabelLinks < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    create_table :abuse_report_label_links do |t|
      t.references :abuse_report, null: false
      t.references :abuse_report_label, null: false
      t.timestamps_with_timezone null: false
    end
  end
end
