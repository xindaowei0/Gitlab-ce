# frozen_string_literal: true

class CreateJobTokenPermissions < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  enable_lock_retries!

  def change
    create_table :ci_job_token_permissions, force: :cascade do |t| # rubocop:disable Migration/EnsureFactoryForTable -- factory at ci/job_token/permissions.rb
      t.bigint :source_project_id, null: false, index: true
      t.jsonb :policies, default: [], null: false

      t.timestamps_with_timezone null: false
    end
  end
end
