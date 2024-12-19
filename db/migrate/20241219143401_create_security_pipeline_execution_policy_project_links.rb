# frozen_string_literal: true

class CreateSecurityPipelineExecutionPolicyProjectLinks < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  PROJECT_INDEX_NAME = 'index_pep_policy_project_links_project_id'
  UNIQUE_INDEX_NAME = 'unique_pep_policy_project_links_project_security_policy'
  PROJECT_REF_INDEX_NAME = 'index_pep_policy_project_links_project_id_ref'

  def up
    create_table :security_pipeline_execution_policy_project_links do |t|
      t.bigint :project_id, null: false, index: { name: PROJECT_INDEX_NAME }
      t.bigint :security_policy_id, null: false
      t.text :ref, limit: 255, null: true

      t.index [:security_policy_id, :project_id], unique: true, name: UNIQUE_INDEX_NAME
      t.index [:project_id, :ref], name: PROJECT_REF_INDEX_NAME
    end
  end

  def down
    drop_table :security_pipeline_execution_policy_project_links
  end
end
