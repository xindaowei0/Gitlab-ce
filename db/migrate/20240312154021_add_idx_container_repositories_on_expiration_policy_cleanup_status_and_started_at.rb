# frozen_string_literal: true

class AddIdxContainerRepositoriesOnExpirationPolicyCleanupStatusAndStartedAt < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.10'

  INDEX_NAME = 'idx_cont_repos_on_exp_policy_cleanup_status_and_started_at'

  def up
    add_concurrent_index :container_repositories, %i[expiration_policy_cleanup_status expiration_policy_started_at],
      name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :container_repositories, INDEX_NAME
  end
end
