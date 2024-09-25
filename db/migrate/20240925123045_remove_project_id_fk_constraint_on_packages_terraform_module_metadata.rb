# frozen_string_literal: true

class RemoveProjectIdFkConstraintOnPackagesTerraformModuleMetadata < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.5'

  FK_NAME = 'fk_rails_d48f21a84b'

  def up
    with_lock_retries do
      remove_foreign_key_if_exists(
        :packages_terraform_module_metadata,
        column: :project_id,
        on_delete: :nullify,
        name: FK_NAME
      )
    end
  end

  def down
    # Validation is skipped here, so if rolled back, this will need to be revalidated in a separate migration
    add_concurrent_foreign_key(
      :packages_terraform_module_metadata,
      :projects,
      column: :project_id,
      on_delete: :nullify,
      name: FK_NAME
    )
  end
end
