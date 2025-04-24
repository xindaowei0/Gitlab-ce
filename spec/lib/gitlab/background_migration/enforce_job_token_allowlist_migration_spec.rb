# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::EnforceJobTokenAllowlistMigration, feature_category: :secrets_management do
  let(:project1) { table(:projects).create(:project, ci_inbound_job_token_scope_enabled: false) }
  let(:project2) { table(:projects).create(:project, ci_inbound_job_token_scope_enabled: false) }
  let(:project3) { table(:projects).create(:project, ci_inbound_job_token_scope_enabled: true) }

  let(:migration_attrs) do
    {
      start_id: 1,
      end_id: 1000,
      batch_table: :project_ci_cd_settings,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    }
  end

  it 'updates the inbound_job_token_scope_enabled for all projects' do
    expect do
      described_class.new(**migration_attrs).perform
    end.to change { project1.reload.ci_inbound_job_token_scope_enabled }.from(false).to(true)
      .and change { project2.reload.ci_inbound_job_token_scope_enabled }.from(false).to(true)
      .and not_change { project3.reload.ci_inbound_job_token_scope_enabled }.from(true)
  end
end
