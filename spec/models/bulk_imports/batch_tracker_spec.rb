# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkImports::BatchTracker, type: :model, feature_category: :importers do
  describe 'associations' do
    it { is_expected.to belong_to(:tracker) }
  end

  describe 'validations' do
    subject { build(:bulk_import_batch_tracker) }

    it { is_expected.to validate_presence_of(:batch_number) }
    it { is_expected.to validate_uniqueness_of(:batch_number).scoped_to(:tracker_id) }
  end

  describe 'scopes' do
    describe '.in_progress' do
      it 'returns only batches that are in progress' do
        created = create(:bulk_import_batch_tracker, :created)
        started = create(:bulk_import_batch_tracker, :started)
        create(:bulk_import_batch_tracker, :finished)
        create(:bulk_import_batch_tracker, :timeout)
        create(:bulk_import_batch_tracker, :failed)
        create(:bulk_import_batch_tracker, :skipped)

        expect(described_class.in_progress).to contain_exactly(created, started)
      end
    end
  end

  describe 'batch canceling' do
    it 'marks batch as canceled' do
      batch = create(:bulk_import_batch_tracker, :created)

      batch.cancel!

      expect(batch.reload.canceled?).to eq(true)
    end
  end

  describe 'db trigger' do
    it 'sets the appropriate sharding key column when the organization is set' do
      entity = create(:bulk_import_entity)
      entity.reload
      expect(entity.organization_id).not_to be_nil
      expect(entity.namespace_id).to be_nil
      expect(entity.project_id).to be_nil

      tracker = create(:bulk_import_tracker, entity: entity)
      tracker.reload
      expect(tracker.organization_id).to eq(entity.organization_id)
      expect(tracker.namespace_id).to be_nil
      expect(tracker.project_id).to be_nil

      batch_tracker = create(:bulk_import_batch_tracker, tracker: tracker)
      batch_tracker.reload
      expect(batch_tracker.organization_id).to eq(tracker.organization_id)
      expect(batch_tracker.namespace_id).to be_nil
      expect(batch_tracker.project_id).to be_nil
    end

    it 'sets the appropriate sharding key column when the group is set' do
      group = create(:group)
      entity = create(:bulk_import_entity, :group_entity, group: group)
      entity.reload
      expect(entity.namespace_id).not_to be_nil
      expect(entity.project_id).to be_nil

      tracker = create(:bulk_import_tracker, entity: entity)
      tracker.reload
      expect(tracker.organization_id).to be_nil
      expect(tracker.namespace_id).to eq(entity.namespace_id)
      expect(tracker.project_id).to be_nil

      batch_tracker = create(:bulk_import_batch_tracker, tracker: tracker)
      batch_tracker.reload
      expect(batch_tracker.organization_id).to be_nil
      expect(batch_tracker.namespace_id).to eq(tracker.namespace_id)
      expect(batch_tracker.project_id).to be_nil
    end

    it 'sets the appropriate sharding key column when the project is set' do
      project = create(:project)
      entity = create(:bulk_import_entity, :project_entity, project: project)
      entity.reload
      expect(entity.project_id).not_to be_nil

      tracker = create(:bulk_import_tracker, entity: entity)
      tracker.reload
      expect(tracker.organization_id).to be_nil
      expect(tracker.namespace_id).to be_nil
      expect(tracker.project_id).to eq(entity.project_id)

      batch_tracker = create(:bulk_import_batch_tracker, tracker: tracker)
      batch_tracker.reload
      expect(batch_tracker.organization_id).to be_nil
      expect(batch_tracker.namespace_id).to be_nil
      expect(batch_tracker.project_id).to eq(tracker.project_id)
    end
  end
end
