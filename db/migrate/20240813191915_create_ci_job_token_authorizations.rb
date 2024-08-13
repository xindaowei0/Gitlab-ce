# frozen_string_literal: true

class CreateCiJobTokenAuthorizations < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  INDEX_NAME = 'index_ci_job_token_authorizations_on_source_and_target_project'

  def change
    create_table(:ci_job_token_authorizations, if_not_exists: true) do |t| # rubocop:disable Migration/EnsureFactoryForTable -- factory at ci/job_token/authorizations.rb
      t.timestamps_with_timezone
      t.bigint :source_project_id, null: false
      t.bigint :target_project_id, null: false
      t.datetime_with_timezone :last_authorized_at, null: false

      t.index [:source_project_id, :target_project_id], unique: true, name: INDEX_NAME
    end
  end
end
