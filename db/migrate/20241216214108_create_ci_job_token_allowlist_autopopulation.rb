# frozen_string_literal: true

class CreateCiJobTokenAllowlistAutopopulation < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  INDEX_NAME = 'idx_allowlist_autopopulations_on_project_id_and_status'

  def change
    create_table(:ci_job_token_allowlist_autopopulations) do |t| # rubocop:disable Migration/EnsureFactoryForTable -- can't find exiting factory
      t.bigint :project_id, null: false
      t.bigint :user_id, null: false
      t.text :jid, limit: 255
      t.integer :job_type, null: false, limit: 2
      t.integer :status, default: 0, null: false, limit: 2
      t.text :error_message, limit: 255
      t.datetime_with_timezone :started_at, null: false
      t.datetime_with_timezone :completed_at, null: true
      t.timestamps_with_timezone null: false

      t.index [:project_id, :status], name: INDEX_NAME
    end
  end
end
