# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::ImportExport::RelationImportWorker, feature_category: :importers do
  let_it_be_with_reload(:tracker) { create(:relation_import_tracker, status: 'created') }
  let_it_be(:user) { create(:user) }
  let(:worker) { described_class.new }
  let(:uploaded_file) do
    UploadedFile.new(
      'spec/features/projects/import_export/test_project_export.tar.gz',
      filename: 'test_project_export.tar.gz'
    )
  end

  subject(:perform) { worker.perform(tracker.id, user.id) }

  context 'when the import succeeds' do
    before do
      tracker.project.update!(import_export_upload: create(
        :import_export_upload,
        import_file: fixture_file_upload('spec/features/projects/import_export/test_project_export.tar.gz')
      ))
    end

    it 'marks the tracker as finished' do
      expect { perform }.to change { tracker.reload.finished? }.from(false).to(true)
    end
  end

  context 'when there import fails' do
    it 'marks the tracker as failed' do
      expect { perform }.to change { tracker.reload.failed? }.from(false).to(true)
    end

    it 'creates a record of the failure' do
      expect { perform }.to change { tracker.reload.project.import_failures.count }.by(1)
    end
  end

  context 'when there is already an import in progress' do
    it 'does not import the relation' do
      tracker.start!

      expect(worker).not_to receive(:process_import)

      perform
    end

    it 'does not log an error' do
      tracker.start!

      expect { perform }.not_to change { tracker.reload.project.import_failures.count }
    end
  end
end
