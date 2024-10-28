# frozen_string_literal: true

class EnsureUniqueIdForCiRunnerTags < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::UniquenessHelpers

  milestone '17.6'

  enable_lock_retries!

  TABLE_NAME = :ci_runner_tags
  SEQ_NAME = :ci_runner_tags_id_seq

  def up
    ensure_unique_id(TABLE_NAME, seq: SEQ_NAME)
  end

  def down
    revert_ensure_unique_id(TABLE_NAME, seq: SEQ_NAME)
  end
end
