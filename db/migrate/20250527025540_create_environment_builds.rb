# frozen_string_literal: true

class CreateEnvironmentBuilds < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :job_environments do |t|
      t.bigint :project_id, null: false, index: true
      t.bigint :environment_id, null: false, index: true
      t.bigint :ci_pipeline_id, null: false, index: true
      t.bigint :ci_build_id
      t.bigint :ci_bridge_id
      t.bigint :deployment_id, index: true
      t.jsonb :options, null: false, default: {}

      t.index [:ci_build_id, :environment_id], unique: true, where: 'ci_build_id IS NOT NULL'
      t.index [:ci_bridge_id, :environment_id], unique: true, where: 'ci_bridge_id IS NOT NULL'
    end
  end
end
