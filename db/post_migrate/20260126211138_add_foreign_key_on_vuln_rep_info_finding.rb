# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddForeignKeyOnVulnRepInfoFinding < Gitlab::Database::Migration[2.3]
  DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = ['20251215165934']
  milestone '18.9'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :vulnerability_representation_information, :vulnerability_occurrences,
      column: :vulnerability_occurrence_id,
      on_delete: :cascade,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :vulnerability_representation_information, column: :vulnerability_occurrence_id
    end
  end
end
