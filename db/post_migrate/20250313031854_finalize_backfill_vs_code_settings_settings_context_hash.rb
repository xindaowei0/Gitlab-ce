# frozen_string_literal: true

class FinalizeBackfillVsCodeSettingsSettingsContextHash < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  MIGRATION_NAME = 'BackfillVsCodeSettingsSettingsContextHash'

  def change
    ensure_batched_background_migration_is_finished(
      job_class_name: MIGRATION_NAME,
      table_name: :vs_code_settings,
      column_name: :id,
      job_arguments: [],
      finalize: true
    )
  end
end
