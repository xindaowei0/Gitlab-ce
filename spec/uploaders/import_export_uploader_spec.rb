require 'spec_helper'

describe ImportExportUploader do
  let(:model) { build_stubbed(:import_export_upload) }
  let(:upload) { create(:upload, model: model) }

  subject { described_class.new(model, :import_file) }

  context "object_store is REMOTE" do
    before do
      stub_uploads_object_storage
    end

    include_context 'with storage', described_class::Store::REMOTE

    it_behaves_like 'builds correct paths',
                    store_dir: %r[import_export_upload/import_file/],
                    upload_path: %r[import_export_upload/import_file/]

    describe '#delete_tmp_dir' do
      it 'deletes the cache dir if the CarrierWave cache ID matches' do
        cache_id = CarrierWave.generate_cache_id

        expect(FileUtils).to receive(:rm_rf)

        subject.remember_cache_id(cache_id)
        subject.delete_tmp_dir('dummy')
      end
    end
  end
end
