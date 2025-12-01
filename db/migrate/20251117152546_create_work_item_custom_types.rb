# frozen_string_literal: true

class CreateWorkItemCustomTypes < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  def change
    create_table :work_item_custom_types do |t|
      t.bigint :organization_id
      t.bigint :namespace_id
      t.timestamps_with_timezone null: false
      t.integer :converted_from_system_defined_type_identifier, limit: 2, null: true
      t.integer :icon_name, null: false, limit: 2, default: 0
      t.text :name, null: false, limit: 255
      # Maybe we want to store a plural name so we can build UI text like `12 bugs`
      t.text :plural_name, limit: 255
      # Do we want a description for custom types?
      t.text :description, limit: 1024

      # We likely want to ensure that only one of organization_id or namespace_id is set
      # because there's no point in having both, right?
      t.check_constraint 'num_nonnulls(organization_id, namespace_id) = 1',
        name: 'check_work_item_custom_types_single_parent'
    end
  end
end
