# frozen_string_literal: true

class BackfillProjectIdForCiTriggerRequests < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  restrict_gitlab_migration gitlab_schema: :gitlab_ci
  disable_ddl_transaction!

  TABLE_NAME = :ci_trigger_requests

  def up
    model = define_batchable_model(TABLE_NAME)

    model.each_batch do |batch|
      batch
        .where("#{TABLE_NAME}.trigger_id = ci_triggers.id")
        .update_all('project_id = ci_triggers.project_id FROM ci_triggers')
    end
  end

  def down
    # no-op
  end
end
