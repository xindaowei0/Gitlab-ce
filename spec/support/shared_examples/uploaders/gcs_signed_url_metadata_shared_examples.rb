# frozen_string_literal: true

RSpec.shared_examples 'augmenting GCS signed URL with metadata' do
  let(:has_project) { true }
  let(:connection) do
    {
      provider: 'Google',
      google_storage_access_key_id: 'test-access-id',
      google_storage_secret_access_key: 'secret'
    }
  end

  before do
    stub_object_storage_uploader(
      config: Gitlab.config.packages.object_store.merge(connection: connection),
      uploader: described_class
    )
  end

  it 'augments the url with gitlab metadata' do
    expect(model.file.url).to include(
      "x-goog-custom-audit-gitlab-namespace=#{model.root_namespace.id}",
      "x-goog-custom-audit-gitlab-size-bytes=#{model.size}"
    )
    expect(model.file.url).to include("x-goog-custom-audit-gitlab-project=#{model.project_id}") if has_project
  end

  context 'when an error occurs' do
    before do
      allow(Addressable::URI).to receive(:parse).and_raise(Addressable::URI::InvalidURIError)
    end

    it 'rescues the error' do
      expect { model.file.url }.not_to raise_error
    end
  end
end
