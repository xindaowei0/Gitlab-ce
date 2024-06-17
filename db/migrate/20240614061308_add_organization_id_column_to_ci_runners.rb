# frozen_string_literal: true

class AddOrganizationIdColumnToCiRunners < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  disable_ddl_transaction!

  INDEX_NAME = 'index_ci_runners_on_organization_id_and_id_desc'
  DEFAULT_ORGANIZATION_ID = Organizations::Organization::DEFAULT_ORGANIZATION_ID
  COLUMNS = %i[organization_id id]

  def up
    with_lock_retries do
      add_column :ci_runners, :organization_id, :bigint, null: false, default: DEFAULT_ORGANIZATION_ID,
        if_not_exists: true
    end

    add_concurrent_index :ci_runners, COLUMNS, order: { organization_id: :asc, id: :desc },
      unique: true, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :ci_runners, INDEX_NAME

    with_lock_retries do
      remove_column :ci_runners, :organization_id, if_exists: true
    end
  end
end
