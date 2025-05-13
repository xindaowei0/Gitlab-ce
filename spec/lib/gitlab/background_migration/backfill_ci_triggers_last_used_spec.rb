# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillCiTriggersLastUsed,
  migration: :gitlab_ci, feature_category: :continuous_integration do
  let(:migration) do
    described_class.new(
      batch_table: :ci_triggers,
      batch_column: :id,
      job_arguments: [nil],
      sub_batch_size: 1,
      pause_ms: 2,
      connection: ci_pipeline.connection
    )
  end

  let(:ci_pipeline) { table(:p_ci_pipelines, primary_key: :id) }
  let(:ci_trigger) { table(:ci_triggers) }

  let!(:trigger1) { ci_trigger.create!(owner_id: 1) }
  let!(:trigger2) { ci_trigger.create!(owner_id: 1) }
  let!(:pipeline11) do
    ci_pipeline.create!(partition_id: 100, project_id: 1, trigger_id: trigger1.id, created_at: '2025-01-01')
  end

  let!(:pipeline12) do
    ci_pipeline.create!(partition_id: 100, project_id: 1, trigger_id: trigger1.id, created_at: '2025-02-01')
  end

  let!(:pipeline21) do
    ci_pipeline.create!(partition_id: 100, project_id: 1, trigger_id: trigger2.id, created_at: '2025-03-01')
  end

  it 'updates last_used' do
    expect { migration.perform }
      .to change { trigger1.reload.last_used }.from(nil).to(pipeline12.created_at)
      .and change { trigger2.reload.last_used }.from(nil).to(pipeline21.created_at)
  end
end
