# frozen_string_literal: true

class RemoveIndexesForPartitioningCiJobArtifactStates < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.11'

  TABLE_NAME = :ci_job_artifact_states
  INDEX_VERIFICATION_RETRY_AT_NAME = 'index_job_artifact_states_failed_verification'
  INDEX_NEEDS_VERIFICATION_NAME = 'index_job_artifact_states_needs_verification'
  INDEX_VERIFICATION_STATE_NAME = 'index_job_artifact_states_on_verification_state'
  INDEX_VERIFIED_AT_NAME = 'index_job_artifact_states_pending_verification'

  def up
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_VERIFICATION_RETRY_AT_NAME)
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_NEEDS_VERIFICATION_NAME)
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_VERIFICATION_STATE_NAME)
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_VERIFIED_AT_NAME)
  end

  def down
    add_concurrent_index(
      TABLE_NAME,
      :verification_retry_at,
      where: "verification_state = 3",
      order: 'NULLS FIRST',
      name: INDEX_VERIFICATION_RETRY_AT_NAME)
    add_concurrent_index(
      TABLE_NAME,
      :verification_state,
      where: "verification_state = 0 OR verification_state = 3",
      name: INDEX_NEEDS_VERIFICATION_NAME)
    add_concurrent_index(
      TABLE_NAME,
      :verification_state,
      name: INDEX_VERIFICATION_STATE_NAME)
    add_concurrent_index(
      TABLE_NAME,
      :verified_at,
      where: "verification_state = 0",
      order: 'NULLS FIRST',
      name: INDEX_VERIFIED_AT_NAME)
  end
end
