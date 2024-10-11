# frozen_string_literal: true

class UpdateInstanceIntegrationTable < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  disable_ddl_transaction!

  def up
    add_column :instance_integrations, :project_id, :bigint, null: true
    add_column :instance_integrations, :group_id, :bigint, null: true
    add_column :instance_integrations, :inherit_from_id, :bigint, null: true
    add_column :instance_integrations, :instance, :boolean, default: true

    add_check_constraint :instance_integrations, 'project_id IS NULL', 'project_id_null_constraint'
    add_check_constraint :instance_integrations, 'group_id IS NULL', 'group_id_null_constraint'
    add_check_constraint :instance_integrations, 'inherit_from_id IS NULL', 'inherit_from_id_null_constraint'
    add_check_constraint :instance_integrations, 'instance = TRUE', 'instance_is_true_constraint'

    rename_column_concurrently :instance_integrations, :type, :type_new
  end

  def down
    remove_column :instance_integrations, :project_id
    remove_column :instance_integrations, :group_id
    remove_column :instance_integrations, :inherit_from_id
    remove_column :instance_integrations, :instance

    undo_rename_column_concurrently :instance_integrations, :type_new, :type
  end
end
