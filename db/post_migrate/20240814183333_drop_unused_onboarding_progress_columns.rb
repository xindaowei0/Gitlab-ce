# frozen_string_literal: true

class DropUnusedOnboardingProgressColumns < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  UNUSED_COLUMNS = %i[
    git_pull_at
    subscription_created_at
    scoped_label_created_at
    security_scan_enabled_at
    issue_auto_closed_at
    repository_imported_at
    repository_mirrored_at
    secure_container_scanning_run_at
    secure_secret_detection_run_at
    secure_coverage_fuzzing_run_at
    secure_cluster_image_scanning_run_at
    secure_api_fuzzing_run_at
  ]

  def change
    remove_columns :onboarding_progresses, *UNUSED_COLUMNS, type: :timestamptz
  end
end
