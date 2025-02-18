# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::ImportFileCleanupService, feature_category: :importers do
  subject(:service) { described_class.new }

  describe '#execute' do
    before do
      allow_next_instance_of(::Import::Framework::Logger) do |logger|
        allow(logger).to receive(:info)
      end
    end

    it 'removes old import_file and logs' do
      upload = create(
        :import_export_upload,
        updated_at: 4.days.ago,
        import_file: fixture_file_upload('spec/fixtures/project_export.tar.gz')
      )

      expect_next_instance_of(::Import::Framework::Logger) do |logger|
        expect(logger)
          .to receive(:info)
          .with(
            message: 'Removed ImportExportUpload import_file',
            project_id: upload.project_id,
            group_id: upload.group_id
          )
      end

      expect { service.execute }.to change { upload.reload.import_file.file.nil? }.to(true)

      expect(ImportExportUpload.where(import_file: nil)).to include(upload)
    end

    it 'does not remove new import_file' do
      upload = create(
        :import_export_upload,
        updated_at: 1.day.ago,
        import_file: fixture_file_upload('spec/fixtures/project_export.tar.gz')
      )

      expect(::Import::Framework::Logger).not_to receive(:new)

      expect { service.execute }.not_to change { upload.reload.import_file.file.nil? }

      expect(ImportExportUpload.with_import_file).to include(upload)
    end
  end
end
