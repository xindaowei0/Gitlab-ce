# frozen_string_literal: true

class DropTableApproverGroups < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.6'

  def up
    drop_table :approver_groups
  end

  def down
    create_table :approver_groups do |t|
      t.bigint :target_id, null: false
      t.string :target_type, null: false
      t.bigint :group_id, null: false

      # rubocop:disable Migration/Timestamps, Lint/RedundantCopDisableDirective -- Needs to match old table before removal
      t.timestamps
      # rubocop:enable Migration/Timestamps, Lint/RedundantCopDisableDirective
    end

    add_index :approver_groups, :group_id,
      name: 'index_approver_groups_on_group_id'
    add_index :approver_groups, [:target_id, :target_type],
      name: 'index_approver_groups_on_target_id_and_target_type'

    add_concurrent_foreign_key :approver_groups, :namespaces,
      column: :group_id,
      name: 'fk_rails_1cdcbd7723',
      on_delete: :cascade
  end
end
