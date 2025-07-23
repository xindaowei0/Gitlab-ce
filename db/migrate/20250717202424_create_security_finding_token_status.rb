# frozen_string_literal: true

class CreateSecurityFindingTokenStatus < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def change
    create_table :security_finding_token_statuses, id: false do |t|
      t.bigint :security_finding_id, primary_key: true, default: nil
      t.bigint :project_id, null: false
      t.timestamps_with_timezone null: false
      t.integer :status, limit: 2, null: false, default: 0

      t.index :project_id, name: 'idx_security_finding_token_on_project_id'
    end
  end
end
