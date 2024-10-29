# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::UpdateNamespacesOrganizationId, feature_category: :cell do
  let(:namespaces) { table(:namespaces) }

  let!(:group_with_organization) { namespaces.create!(name: 'my_org', path: 'my-org-1', organization_id: 10) }
  let!(:group_with_default_organization) { namespaces.create!(name: 'my_org', path: 'my-org-2') }
  let!(:group_without_organization) { namespaces.create!(name: 'my_org', path: 'my-org-3', organization_id: nil) }

  subject(:migration_job) do
    described_class.new(
      start_id: namespaces.minimum(:id),
      end_id: namespaces.maximum(:id),
      batch_table: :namespaces,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ActiveRecord::Base.connection
    )
  end

  describe '.perform' do
    it 'updates organization_id' do
      migration_job.perform

      expect(group_with_organization.reload.organization_id).to eq(10)
      expect(group_with_default_organization.reload.organization_id).to eq(1)
      expect(group_without_organization.reload.organization_id).to eq(1)
    end
  end
end
