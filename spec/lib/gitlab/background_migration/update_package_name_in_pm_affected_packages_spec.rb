# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::UpdatePackageNameInPmAffectedPackages, feature_category: :dependency_management do
  let(:pm_advisories) { table(:pm_advisories) }
  let(:pm_affected_packages) { table(:pm_affected_packages) }
  let(:advisory_1) do
    pm_advisories.create!(advisory_xid: 'xid', source_xid: 'xid', identifiers: [], published_date: Date.current)
  end

  let(:affected_package_1) do
    pm_affected_packages.create!(pm_advisory_id: advisory_1.id, purl_type: 8, package_name: 'Django',
      affected_range: '>1')
  end

  let(:affected_package_2) do
    pm_affected_packages.create!(pm_advisory_id: advisory_1.id, purl_type: 6, package_name: 'Django',
      affected_range: '>1')
  end

  let!(:affected_packages) { [affected_package_1, affected_package_2] }

  describe '#perform' do
    subject(:perform_migration) do
      described_class.new(
        start_id: affected_packages.first.id,
        end_id: affected_packages.last.id,
        batch_table: :pm_affected_packages,
        batch_column: :id,
        sub_batch_size: affected_packages.count,
        pause_ms: 0,
        connection: ActiveRecord::Base.connection
      ).perform
    end

    it 'updates package_name with its normalized value' do
      perform_migration

      expect(affected_package_1.reload.package_name).to eq('django')
    end

    it 'does not updated those records with a different purl_type' do
      expect { perform_migration }.not_to change { affected_package_2.reload.package_name }
    end
  end
end
