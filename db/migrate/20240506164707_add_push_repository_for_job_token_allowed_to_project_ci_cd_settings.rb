# frozen_string_literal: true

class AddPushRepositoryForJobTokenAllowedToProjectCiCdSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.1'

  def self.up
    with_lock_retries do
      add_column :project_ci_cd_settings, :push_repository_for_job_token_allowed,
        :boolean, default: false, null: false, if_not_exists: true
    end
  end

  def self.down
    with_lock_retries do
      remove_column :project_ci_cd_settings, :push_repository_for_job_token_allowed,
        if_exists: true
    end
  end
end
