# frozen_string_literal: true

require 'fast_spec_helper'
require 'rspec/parameterized'

RSpec.describe Gitlab::Utils::MimeType do
  describe '.from_io' do
    subject { described_class.from_io(io) }

    context 'input is not an IO' do
      let(:io) { 'test' }

      it 'returns nil' do
        expect(subject).to be_nil
      end
    end

    context 'input is a file' do
      using RSpec::Parameterized::TableSyntax

      where(:fixture, :mime_type) do
        'banana_sample.gif'                 | 'image/gif'
        'rails_sample.jpg'                  | 'image/jpeg'
        'rails_sample.png'                  | 'image/png'
        'rails_sample.bmp'                  | 'image/bmp'
        'rails_sample.tif'                  | 'image/tiff'
        'sample.ico'                        | 'image/vnd.microsoft.icon'
        'sample_doc.md'                     | 'text/plain'
        'csv_empty.csv'                     | 'application/x-empty'
      end

      with_them do
        let(:io) { File.open(File.join(__dir__, '../../../fixtures', fixture)) }

        it { is_expected.to eq(mime_type) }
      end
    end
  end

  describe '.from_string' do
    subject { described_class.from_string(str) }

    context 'input is not a string' do
      let(:str) { nil }

      it { is_expected.to be_nil }
    end

    context 'input is a string' do
      let(:str) { 'plain text' }

      it { is_expected.to eq('text/plain') }
    end
  end

  describe '.from_filename' do
    using RSpec::Parameterized::TableSyntax

    before do
      allow(Gitlab::AppJsonLogger).to receive(:info)
    end

    shared_examples 'log determination' do
      it 'logs the determination' do
        subject

        expect(Gitlab::AppJsonLogger).to have_received(:info).with(
          message: 'determined_mime_type_from_filename',
          determined_content_type: mime_type,
          called_from: 'SendFileUpload'
        )
      end
    end

    shared_examples 'not log determination' do
      it 'does not log the determination' do
        subject

        expect(Gitlab::AppJsonLogger).not_to have_received(:info)
      end
    end

    context 'when default value is not given' do
      where(:filename, :mime_type, :log_example) do
        1             | 'application/octet-stream' | 'not log determination'
        'test.tf'     | 'application/octet-stream' | 'log determination'
        'test.css'    | 'text/css'                 | 'log determination'
        'test.js'     | 'text/javascript'          | 'log determination'
      end

      with_them do
        subject { described_class.from_filename(filename, called_from: 'SendFileUpload') }

        it { is_expected.to eq(mime_type) }

        it_behaves_like params[:log_example]
      end
    end

    context 'when default value is given' do
      where(:filename, :default, :mime_type, :log_example) do
        1          | nil          | nil           | 'not log determination'
        'test.tf'  | nil          | nil           | 'log determination'
        'test.tf'  | 'text/plain' | 'text/plain'  | 'log determination'
        'test.css' | 'text/plain' | 'text/css'    | 'log determination'
      end

      with_them do
        subject { described_class.from_filename(filename, called_from: 'SendFileUpload', default: default) }

        it { is_expected.to eq(mime_type) }

        it_behaves_like params[:log_example]
      end
    end
  end
end
