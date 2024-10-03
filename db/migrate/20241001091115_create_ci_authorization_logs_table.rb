# frozen_string_literal: true

class CreateCiAuthorizationLogsTable < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    create_table :ci_authorization_logs do |t|
      t.bigint :user_id, null: false
      t.bigint :project_id, null: false
      t.bigint :build_id, null: false
      t.string :ability, null: false, limit: 50
      t.string :policy, null: false, limit: 50

      t.timestamps null: false
    end

    add_index :ci_authorization_logs, :project_id, name: 'index_ci_authorization_log_on_project_id'
    add_index :ci_authorization_logs, :user_id, name: 'index_ci_authorization_log_on_user_id'
    add_index :ci_authorization_logs, :build_id, name: 'index_ci_authorization_log_on_build_id'
  end
end
