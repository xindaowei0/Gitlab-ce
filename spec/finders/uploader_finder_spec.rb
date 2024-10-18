# frozen_string_literal: true

require 'spec_helper'

RSpec.describe UploaderFinder do
  describe '#execute' do
    let(:parent) { build(:project) }
    let(:upload) { create(:upload, :issuable_upload, :with_file) }
    let(:secret) { upload.secret }
    let(:file_name) { upload.path }

    subject { described_class.new(parent, secret, file_name).execute }

    before do
      upload.save!
    end

    context "when parent is a namespace" do
      let(:parent) { build(:namespace) }

      context 'when successful' do
        before do
          allow_next_instance_of(NamespaceFileUploader) do |uploader|
            allow(uploader).to receive(:retrieve_from_store!).with(upload.path).and_return(uploader)
          end
        end

        it 'gets the file-like uploader' do
          expect(subject).to be_an_instance_of(NamespaceFileUploader)
          expect(subject.model).to eq(parent)
          expect(subject.secret).to eq(secret)
        end
      end
    end

    context "when parent is a project" do
      context 'when successful' do
        before do
          allow_next_instance_of(FileUploader) do |uploader|
            allow(uploader).to receive(:retrieve_from_store!).with(upload.path).and_return(uploader)
          end
        end

        it 'gets the file-like uploader' do
          expect(subject).to be_an_instance_of(FileUploader)
          expect(subject.model).to eq(parent)
          expect(subject.secret).to eq(secret)
        end
      end
    end

    context 'when path traversal in file name' do
      before do
        upload.path = '/uploads/11111111111111111111111111111111/../../../../../../../../../../../../../../etc/passwd)'
        upload.save!
      end

      it 'returns nil' do
        expect(subject).to be(nil)
      end
    end

    context 'when unexpected failure' do
      before do
        allow_next_instance_of(FileUploader) do |uploader|
          allow(uploader).to receive(:retrieve_from_store!).and_raise(StandardError)
        end
      end

      it 'raises an error' do
        expect { subject }.to raise_error(StandardError)
      end
    end
  end
end
