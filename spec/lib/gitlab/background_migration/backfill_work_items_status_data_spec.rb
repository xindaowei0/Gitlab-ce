# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillWorkItemsStatusData, feature_category: :team_planning do
  let(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }
  let(:namespace) { table(:namespaces).create!(name: 'namespace', path: 'namespace', organization_id: organization.id) }
  let(:project) do
    table(:projects).create!(
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      organization_id: organization.id
    )
  end

  let(:issue_type) { table(:work_item_types).find_by!(namespace_id: nil, base_type: 0) }
  let(:issues_table) { table(:issues) }
  let(:work_item_current_statuses) { table(:work_item_current_statuses) }

  # Issue state_id: 1 = open, 2 = closed
  let(:open_issue) do
    issues_table.create!(
      project_id: project.id,
      namespace_id: namespace.id,
      work_item_type_id: issue_type.id,
      title: 'Open issue',
      state_id: 1
    )
  end

  let(:closed_issue) do
    issues_table.create!(
      project_id: project.id,
      namespace_id: namespace.id,
      work_item_type_id: issue_type.id,
      title: 'Closed issue',
      state_id: 2
    )
  end

  let(:migration) do
    described_class.new(
      start_id: open_issue.id,
      end_id: closed_issue.id,
      batch_table: :issues,
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    )
  end

  describe '#perform' do
    subject(:migrate) { migration.perform }

    it 'backfills default open status for open issues' do
      migrate

      status = work_item_current_statuses.find_by(work_item_id: open_issue.id)

      expect(status).to be_present
      expect(status.system_defined_status_id).to eq(described_class::DEFAULT_OPEN_STATUS_ID)
      expect(status.namespace_id).to eq(namespace.id)
    end

    it 'backfills default closed status for closed issues' do
      migrate

      status = work_item_current_statuses.find_by(work_item_id: closed_issue.id)

      expect(status).to be_present
      expect(status.system_defined_status_id).to eq(described_class::DEFAULT_CLOSED_STATUS_ID)
      expect(status.namespace_id).to eq(namespace.id)
    end

    it 'handles idempotent updates' do
      # Create an initial status record for the open issue
      work_item_current_statuses.create!(
        work_item_id: open_issue.id,
        namespace_id: namespace.id,
        system_defined_status_id: 999, # Different status ID
        updated_at: 1.day.ago
      )

      # Run migration
      migrate

      # Verify status was updated
      updated_status = work_item_current_statuses.find_by(work_item_id: open_issue.id)

      expect(updated_status).to be_present
      expect(updated_status.system_defined_status_id).to eq(described_class::DEFAULT_OPEN_STATUS_ID)
      expect(updated_status.namespace_id).to eq(namespace.id)
      expect(updated_status.updated_at).to be > 1.minute.ago
    end

    it 'handles empty batches' do
      # Delete the issues to create an empty batch
      issues_table.where(id: [open_issue.id, closed_issue.id]).delete_all

      expect { migrate }.not_to raise_error
      expect(work_item_current_statuses.count).to eq(0)
    end
  end
end
