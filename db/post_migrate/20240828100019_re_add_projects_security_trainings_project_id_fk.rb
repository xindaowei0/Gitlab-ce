# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class ReAddProjectsSecurityTrainingsProjectIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  FOREIGN_KEY_NAME = "fk_rails_f80240fae0"

  def up
    add_concurrent_foreign_key(:security_trainings, :projects,
      name: FOREIGN_KEY_NAME, column: :project_id,
      target_column: :id, on_delete: :cascade, validate: false)
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists(:security_trainings, :projects,
        name: FOREIGN_KEY_NAME, reverse_lock_order: true)
    end
  end
end
