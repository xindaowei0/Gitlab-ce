# frozen_string_literal: true

class FixNonexistingTimelogUsers < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.0'

  BATCH_SIZE = 1_000

  class User < MigrationRecord
    self.table_name = 'users'
  end

  def up
    ghost_id = User.where(user_type: 5).first&.id

    return unless ghost_id

    timelog_model = define_batchable_model('timelogs')
    timelog_model.each_batch(of: BATCH_SIZE) do |relation|
      connection.execute <<~SQL
        UPDATE timelogs
        SET user_id = #{ghost_id}
        FROM timelogs t
        LEFT JOIN users u
        ON u.id = t.user_id
        WHERE t.id IN (#{relation.select(:id).to_sql}) AND u.id IS NULL
      SQL
    end
  end

  def down
    # noop -- this is a data migration and can't be reversed
  end
end
