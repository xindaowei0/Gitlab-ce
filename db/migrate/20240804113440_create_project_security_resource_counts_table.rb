# frozen_string_literal: true

class CreateProjectSecurityResourceCountsTable < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def up
    create_table :project_security_resource_counts do |t|
      t.references :project, foreign_key: { on_delete: :cascade }, index: true, null: false
      t.bigint :namespace_id, index: true, null: false
      t.bigint :vulnerability_count, null: true
    end
  end

  def down
    drop_table :project_security_resource_counts
  end
end
