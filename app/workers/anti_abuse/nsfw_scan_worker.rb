# frozen_string_literal: true

module AntiAbuse
  class NsfwScanWorker
    include ApplicationWorker

    data_consistency :sticky
    idempotent!

    sidekiq_options retry: 3

    feature_category :insider_threat
    worker_resource_boundary :memory

    IMAGE_CONTENT_TYPES = %w[
      image/jpeg
      image/png
      image/gif
      image/webp
      image/bmp
    ].freeze

    MAX_FILE_SIZE = 50.megabytes
    SCAN_TIMEOUT = 60.seconds

    def perform(upload_id)
      upload = find_upload(upload_id)
      return unless upload
      return if upload.trust_and_safety_report.present?
      return unless scannable?(upload)

      scan_upload(upload)
    rescue StandardError => e
      Gitlab::AppLogger.error(
        message: "AntiAbuse::NsfwScanWorker: failed to scan upload",
        upload_id: upload_id,
        error: e.message
      )

      AntiAbuse::TrustAndSafetyReport.create_with_error!(upload: upload, error: e.message) if upload
    end

    private

    def find_upload(upload_id)
      Upload.find_by(id: upload_id) # rubocop:disable CodeReuse/ActiveRecord -- No suitable finder for Upload by ID
    end

    def scannable?(upload)
      return false unless upload.local?
      return false unless upload.exist?
      return false if upload.size > MAX_FILE_SIZE

      content_type = Marcel::MimeType.for(Pathname.new(upload.absolute_path))
      IMAGE_CONTENT_TYPES.include?(content_type)
    end

    def scan_upload(upload)
      predictions = Timeout.timeout(SCAN_TIMEOUT, Timeout::Error, 'NSFW scan timed out') do
        NSFW::Image.predictions(upload.absolute_path)
      end

      AntiAbuse::TrustAndSafetyReport.create_from_predictions!(
        upload: upload,
        predictions: predictions
      )

      return unless AntiAbuse::TrustAndSafetyReport.nsfw_flagged?(predictions)

      Gitlab::AppLogger.info(
        message: "AntiAbuse::NsfwScanWorker: NSFW content detected",
        upload_id: upload.id,
        nsfw_score: predictions['porn'].to_f + predictions['sexy'].to_f + predictions['hentai'].to_f
      )
    end
  end
end
