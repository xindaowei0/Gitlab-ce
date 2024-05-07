# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkImports::Export, type: :model, feature_category: :importers do
  describe 'associations' do
    it { is_expected.to belong_to(:group) }
    it { is_expected.to belong_to(:project) }
    it { is_expected.to have_one(:upload) }
    it { is_expected.to have_many(:batches) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:relation) }
    it { is_expected.to validate_presence_of(:status) }

    context 'when not associated with a group or project' do
      it 'is invalid' do
        export = build(:bulk_import_export, group: nil, project: nil)

        expect(export).not_to be_valid
      end
    end

    context 'when associated with a group' do
      it 'is valid' do
        export = build(:bulk_import_export, group: build(:group), project: nil)

        expect(export).to be_valid
      end
    end

    context 'when associated with a project' do
      it 'is valid' do
        export = build(:bulk_import_export, group: nil, project: build(:project))

        expect(export).to be_valid
      end
    end

    context 'when relation is invalid' do
      it 'is invalid' do
        export = build(:bulk_import_export, relation: 'unsupported')

        expect(export).not_to be_valid
        expect(export.errors).to include(:relation)
      end
    end
  end

  describe 'scopes' do
    let_it_be(:project_1) { create(:project) }
    let_it_be(:project_2) { create(:project) }
    let_it_be(:group) { create(:group) }

    describe '.by_portable' do
      let(:export_1) { create(:bulk_import_export, project: project_1) }
      let(:export_2) { create(:bulk_import_export, project: project_2) }
      let(:export_3) { create(:bulk_import_export, group: group) }

      it 'returns exports for the portable' do
        allow(group).to receive(:id).and_return(project_1.id)

        expect(described_class.by_portable(project_1)).to contain_exactly(export_1)
      end
    end

    describe '.by_relation_and_portable' do
      let(:export_1) { create(:bulk_import_export, project: project_1, relation: 'labels') }
      let(:export_2) { create(:bulk_import_export, project: project_1, relation: 'user_contributions') }
      let(:export_3) { create(:bulk_import_export, project: project_2, relation: 'labels') }
      let(:export_4) { create(:bulk_import_export, project: project_2, relation: 'user_contributions') }

      it 'returns bulk_import_exports for the given relation' do
        expect(described_class.by_relation_and_portable('labels', project_1)).to contain_exactly(export_1)
      end
    end

    describe '.by_status_and_portable' do
      let(:export_1) { create(:bulk_import_export, :finished, project: project_1, relation: 'labels') }
      let(:export_2) { create(:bulk_import_export, :started, project: project_1, relation: 'user_contributions') }
      let(:export_3) { create(:bulk_import_export, :finished, project: project_2, relation: 'labels') }
      let(:export_4) { create(:bulk_import_export, :started, project: project_2, relation: 'user_contributions') }

      it 'returns bulk_import_exports for the given relation' do
        expect(described_class.by_status_and_portable(0, project_1)).to contain_exactly(export_2)
      end
    end
  end

  describe '#portable' do
    context 'when associated with project' do
      it 'returns project' do
        export = create(:bulk_import_export, project: create(:project), group: nil)

        expect(export.portable).to be_instance_of(Project)
      end
    end

    context 'when associated with group' do
      it 'returns group' do
        export = create(:bulk_import_export)

        expect(export.portable).to be_instance_of(Group)
      end
    end
  end

  describe '#config' do
    context 'when associated with project' do
      it 'returns project config' do
        export = create(:bulk_import_export, project: create(:project), group: nil)

        expect(export.config).to be_instance_of(BulkImports::FileTransfer::ProjectConfig)
      end
    end

    context 'when associated with group' do
      it 'returns group config' do
        export = create(:bulk_import_export)

        expect(export.config).to be_instance_of(BulkImports::FileTransfer::GroupConfig)
      end
    end
  end

  describe '#remove_existing_upload!' do
    context 'when upload exists' do
      it 'removes the upload' do
        export = create(:bulk_import_export)
        upload = create(:bulk_import_export_upload, export: export)
        upload.update!(export_file: fixture_file_upload('spec/fixtures/bulk_imports/gz/labels.ndjson.gz'))

        expect_any_instance_of(BulkImports::ExportUpload) do |upload|
          expect(upload).to receive(:remove_export_file!)
          expect(upload).to receive(:save!)
        end

        export.remove_existing_upload!
      end
    end

    context 'when upload does not exist' do
      it 'returns' do
        export = build(:bulk_import_export)

        expect { export.remove_existing_upload! }.not_to change { export.upload }
      end
    end
  end
end
