# frozen_string_literal: true

class FixPickUpAtCiDeletedObjects < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  restrict_gitlab_migration gitlab_schema: :gitlab_ci
  disable_ddl_transaction!

  BATCH_SIZE = 1_000

  def up
    annotations_model = define_batchable_model('ci_deleted_objects')

    annotations_model.each_batch(column: :id) do |batch|
      batch
        .update_all(pick_up_at: 1.hour.from_now)
    end
  end

  def down
    # no-op
  end
end
