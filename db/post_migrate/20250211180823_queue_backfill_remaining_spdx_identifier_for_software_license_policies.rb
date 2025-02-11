# frozen_string_literal: true

# -- The introduced_by_url is set but rubocop returned the error
#  Invalid introduced_by_url url for the dictionary.
# Please use the following format: https://gitlab.com/gitlab-org/gitlab/-/merge_requests/XXX
class QueueBackfillRemainingSpdxIdentifierForSoftwareLicensePolicies < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "BackfillRemainingSpdxIdentifierForSoftwareLicensePolicies"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    queue_batched_background_migration(
      MIGRATION,
      :software_license_policies,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :software_license_policies, :id, [])
  end
end
