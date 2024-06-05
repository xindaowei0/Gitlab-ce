# frozen_string_literal: true

class CreateSecurityPoliciesProjects < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    create_table :security_policies_projects do |t|
      t.bigint :project_id, null: false
      t.bigint :security_policy_id, null: false

      t.index :project_id
      t.index :security_policy_id
    end
  end

  def down
    drop_table :security_policies_projects
  end
end
