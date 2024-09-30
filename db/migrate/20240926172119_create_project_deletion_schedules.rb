# frozen_string_literal: true

class CreateProjectDeletionSchedules < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def up
    create_table :project_deletion_schedules do |t| # rubocop:disable Migration/EnsureFactoryForTable -- https://gitlab.com/gitlab-org/gitlab/-/issues/492400
      t.bigint :project_id, null: false
      t.bigint :user_id, null: false
      t.timestamps_with_timezone :marked_for_deletion_at, null: false

      t.index :user_id
      t.index :marked_for_deletion_at
    end
  end

  def down
    drop_table :project_deletion_schedules
  end
end
