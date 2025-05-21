# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::NoOpUpdate, feature_category: :team_planning do
  let(:namespaces) { table(:namespaces) }
  let(:issues) { table(:issues) }
  let(:labels) { table(:labels) }
  let(:resource_label_events) { table(:resource_label_events) }

  let!(:work_item_type_id) { table(:work_item_types).where(base_type: 1).first.id }
  let!(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }

  let!(:namespace) { namespaces.create!(name: 'Namespace', path: 'namespace', organization_id: organization.id) }

  let!(:issue1) { issues.create!(title: 'Issue 1', namespace_id: namespace.id, work_item_type_id: work_item_type_id) }
  let!(:issue2) { issues.create!(title: 'Issue 2', namespace_id: namespace.id, work_item_type_id: work_item_type_id) }

  let!(:label) { labels.create!(title: 'Label', group_id: namespace.id) }

  let!(:label_events_attrs) do
    [
      { issue_id: issue1.id, label_id: label.id, action: 1, created_at: Time.current },
      { issue_id: issue1.id, label_id: label.id, action: 2, created_at: Time.current },
      { issue_id: issue2.id, label_id: label.id, action: 2, created_at: Time.current }
    ]
  end

  describe '#perform' do
    before do
      resource_label_events.create!(issue_id: issue1.id, label_id: label.id, action: 1, created_at: Time.current)
      resource_label_events.create!(issue_id: issue1.id, label_id: label.id, action: 2, created_at: Time.current)
      resource_label_events.create!(issue_id: issue2.id, label_id: label.id, action: 2, created_at: Time.current)
    end

    it 'leaves the records unchanged' do
      start_id = resource_label_events.minimum(:id)
      end_id = resource_label_events.maximum(:id)

      expect(resource_label_events.count).to eq(3)

      event_attributes = resource_label_events.all.map(&:attributes)

      described_class.new(
        start_id: start_id,
        end_id: end_id,
        batch_table: :resource_label_events,
        batch_column: :id,
        sub_batch_size: 2,
        pause_ms: 0,
        connection: ApplicationRecord.connection
      ).perform

      expect(resource_label_events.count).to eq(3)
      expect(resource_label_events.all.map(&:attributes)).to match_array(event_attributes)
    end
  end
end
