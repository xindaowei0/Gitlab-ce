# frozen_string_literal: true

require 'spec_helper'
require 'nsfw'

RSpec.describe AntiAbuse::NsfwScanWorker, feature_category: :insider_threat do
  let(:worker) { described_class.new }

  describe '#perform' do
    let(:upload) { create(:upload, :with_file) }

    context 'when upload does not exist' do
      it 'does nothing' do
        expect { worker.perform(non_existing_record_id) }.not_to raise_error
      end
    end

    context 'when upload already has a report' do
      before do
        create(:anti_abuse_trust_and_safety_report, upload: upload)
      end

      it 'does not create another report' do
        expect { worker.perform(upload.id) }.not_to change { AntiAbuse::TrustAndSafetyReport.count }
      end
    end

    context 'when upload is not scannable' do
      context 'when file does not exist' do
        before do
          allow_next_instance_of(Upload) do |instance|
            allow(instance).to receive(:exist?).and_return(false)
          end
        end

        it 'does not create a report' do
          expect { worker.perform(upload.id) }.not_to change { AntiAbuse::TrustAndSafetyReport.count }
        end
      end

      context 'when file is not local' do
        before do
          upload.update!(store: ObjectStorage::Store::REMOTE)
        end

        it 'does not create a report' do
          expect { worker.perform(upload.id) }.not_to change { AntiAbuse::TrustAndSafetyReport.count }
        end
      end

      context 'when file is too large' do
        before do
          upload.update!(size: described_class::MAX_FILE_SIZE + 1)
        end

        it 'does not create a report' do
          expect { worker.perform(upload.id) }.not_to change { AntiAbuse::TrustAndSafetyReport.count }
        end
      end

      context 'when file is not an image' do
        before do
          allow(Marcel::MimeType).to receive(:for).and_return('application/pdf')
        end

        it 'does not create a report' do
          expect { worker.perform(upload.id) }.not_to change { AntiAbuse::TrustAndSafetyReport.count }
        end
      end
    end

    context 'when upload is scannable', :aggregate_failures do
      let(:predictions) do
        { 'neutral' => 0.90, 'drawings' => 0.03, 'hentai' => 0.02, 'porn' => 0.03, 'sexy' => 0.02 }
      end

      before do
        allow(Marcel::MimeType).to receive(:for).and_return('image/jpeg')
        allow(NSFW::Image).to receive(:predictions).and_return(predictions)
      end

      it 'creates a trust and safety report' do
        expect { worker.perform(upload.id) }.to change { AntiAbuse::TrustAndSafetyReport.count }.by(1)

        report = upload.reload.trust_and_safety_report
        expect(report.nsfw_flagged).to be false
        expect(report.score_neutral).to eq(0.90)
      end

      context 'when NSFW content is detected' do
        let(:predictions) do
          { 'neutral' => 0.10, 'drawings' => 0.05, 'hentai' => 0.10, 'porn' => 0.60, 'sexy' => 0.15 }
        end

        it 'flags the report and logs' do
          expect(Gitlab::AppLogger).to receive(:info).with(
            hash_including(message: "AntiAbuse::NsfwScanWorker: NSFW content detected")
          )

          worker.perform(upload.id)

          expect(upload.reload.trust_and_safety_report.nsfw_flagged).to be true
        end
      end

      context 'when an error occurs during scanning' do
        before do
          allow(NSFW::Image).to receive(:predictions).and_raise(StandardError.new('Model failed'))
        end

        it 'creates a report with error' do
          worker.perform(upload.id)

          report = upload.reload.trust_and_safety_report
          expect(report.scan_error).to eq('Model failed')
          expect(report.nsfw_flagged).to be false
        end

        it 'logs the error' do
          allow(Gitlab::AppLogger).to receive(:error)

          worker.perform(upload.id)

          expect(Gitlab::AppLogger).to have_received(:error).with(
            hash_including(message: "AntiAbuse::NsfwScanWorker: failed to scan upload")
          )
        end
      end

      context 'when scanning times out' do
        before do
          allow(NSFW::Image).to receive(:predictions).and_raise(Timeout::Error.new('NSFW scan timed out'))
        end

        it 'creates a report with timeout error' do
          worker.perform(upload.id)

          report = upload.reload.trust_and_safety_report
          expect(report.scan_error).to eq('NSFW scan timed out')
          expect(report.nsfw_flagged).to be false
        end
      end
    end
  end

  describe 'IMAGE_CONTENT_TYPES' do
    it 'includes common image formats' do
      expect(described_class::IMAGE_CONTENT_TYPES).to include(
        'image/jpeg', 'image/png', 'image/gif', 'image/webp'
      )
    end
  end

  describe 'MAX_FILE_SIZE' do
    it 'is 50 megabytes' do
      expect(described_class::MAX_FILE_SIZE).to eq(50.megabytes)
    end
  end
end
