# frozen_string_literal: true

module AntiAbuse
  class TrustAndSafetyReport < ApplicationRecord
    SCORE_KEYS = %w[neutral drawings hentai porn sexy].freeze
    NSFW_SCORE_KEYS = %w[porn sexy hentai].freeze
    SAFE_SCORE_KEYS = %w[neutral drawings].freeze
    NSFW_THRESHOLD = 0.5

    self.table_name = 'upload_trust_and_safety_reports'

    belongs_to :upload, optional: false

    validates :upload, presence: true, uniqueness: true

    scope :nsfw, -> { where(nsfw_flagged: true) }
    scope :not_nsfw, -> { where(nsfw_flagged: false) }
    scope :with_errors, -> { where.not(scan_error: nil) }
    scope :without_errors, -> { where(scan_error: nil) }

    def self.create_from_predictions!(upload:, predictions:)
      scores = SCORE_KEYS.to_h { |key| [:"score_#{key}", predictions[key]] }

      report = find_or_initialize_by(upload: upload)
      return report if report.persisted?

      report.assign_attributes(
        nsfw_flagged: nsfw_flagged?(predictions),
        **scores
      )
      report.save!
      report
    rescue ActiveRecord::RecordNotUnique
      find_by!(upload: upload)
    end

    def self.create_with_error!(upload:, error:)
      report = find_or_initialize_by(upload: upload)
      return report if report.persisted?

      report.assign_attributes(
        nsfw_flagged: false,
        scan_error: error.to_s.truncate(1000)
      )
      report.save!
      report
    rescue ActiveRecord::RecordNotUnique
      find_by!(upload: upload)
    end

    def self.nsfw_flagged?(predictions)
      nsfw_score = predictions.values_at(*NSFW_SCORE_KEYS).sum
      nsfw_score >= NSFW_THRESHOLD
    end

    def nsfw_score
      NSFW_SCORE_KEYS.sum { |key| read_attribute(:"score_#{key}").to_f }
    end

    def safe_score
      SAFE_SCORE_KEYS.sum { |key| read_attribute(:"score_#{key}").to_f }
    end

    def scanned?
      scan_error.nil?
    end

    def scan_failed?
      scan_error.present?
    end
  end
end
