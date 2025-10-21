# frozen_string_literal: true

class EnableProjectStudioForEarlyAccessParticipants < Gitlab::Database::Migration[2.3]
  milestone '18.6'
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  BATCH_SIZE = 50

  class UserPreference < MigrationRecord
    self.table_name = :user_preferences

    include EachBatch
  end

  def up
    return unless ::Gitlab.com?

    UserPreference.where(early_access_program_participant: true)
      .each_batch(of: BATCH_SIZE) do |batch|
        batch.update_all(project_studio_enabled: true)
      end
  end

  def down
    # no-op
  end
end
