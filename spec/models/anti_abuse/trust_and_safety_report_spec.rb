# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AntiAbuse::TrustAndSafetyReport, feature_category: :insider_threat do
  describe 'associations' do
    it { is_expected.to belong_to(:upload).required }
  end

  describe 'validations' do
    subject { build(:anti_abuse_trust_and_safety_report) }

    it { is_expected.to validate_presence_of(:upload) }
    it { is_expected.to validate_uniqueness_of(:upload) }
  end

  describe 'scopes' do
    let_it_be(:flagged_report) { create(:anti_abuse_trust_and_safety_report, nsfw_flagged: true) }
    let_it_be(:safe_report) { create(:anti_abuse_trust_and_safety_report, nsfw_flagged: false) }
    let_it_be(:error_report) { create(:anti_abuse_trust_and_safety_report, scan_error: 'Some error') }

    describe '.nsfw' do
      it 'returns only flagged reports' do
        expect(described_class.nsfw).to contain_exactly(flagged_report)
      end
    end

    describe '.not_nsfw' do
      it 'returns only non-flagged reports' do
        expect(described_class.not_nsfw).to contain_exactly(safe_report, error_report)
      end
    end

    describe '.with_errors' do
      it 'returns reports with scan errors' do
        expect(described_class.with_errors).to contain_exactly(error_report)
      end
    end

    describe '.without_errors' do
      it 'returns reports without scan errors' do
        expect(described_class.without_errors).to contain_exactly(flagged_report, safe_report)
      end
    end
  end

  describe '.create_from_predictions!' do
    let(:upload) { create(:upload) }
    let(:safe_predictions) do
      { 'neutral' => 0.90, 'drawings' => 0.03, 'hentai' => 0.02, 'porn' => 0.03, 'sexy' => 0.02 }
    end

    let(:unsafe_predictions) do
      { 'neutral' => 0.10, 'drawings' => 0.05, 'hentai' => 0.10, 'porn' => 0.60, 'sexy' => 0.15 }
    end

    it 'creates a report with correct scores for safe image' do
      report = described_class.create_from_predictions!(upload: upload, predictions: safe_predictions)

      expect(report.nsfw_flagged).to be false
      expect(report.score_neutral).to eq(0.90)
      expect(report.score_porn).to eq(0.03)
    end

    it 'creates a flagged report for unsafe image' do
      report = described_class.create_from_predictions!(upload: upload, predictions: unsafe_predictions)

      expect(report.nsfw_flagged).to be true
      expect(report.score_porn).to eq(0.60)
    end

    context 'when report already exists' do
      before do
        described_class.create_from_predictions!(upload: upload, predictions: safe_predictions)
      end

      it 'returns the existing report' do
        report = described_class.create_from_predictions!(upload: upload, predictions: unsafe_predictions)

        expect(report.nsfw_flagged).to be false
        expect(described_class.where(upload: upload).count).to eq(1)
      end
    end

    context 'when race condition occurs' do
      it 'handles RecordNotUnique by returning existing record' do
        existing = create(:anti_abuse_trust_and_safety_report, upload: upload)
        new_report = build(:anti_abuse_trust_and_safety_report, upload: upload)

        allow(described_class).to receive(:find_or_initialize_by).and_return(new_report)
        allow(new_report).to receive(:persisted?).and_return(false)
        allow(new_report).to receive(:save!).and_raise(ActiveRecord::RecordNotUnique)

        result = described_class.create_from_predictions!(upload: upload, predictions: safe_predictions)

        expect(result).to eq(existing)
      end
    end
  end

  describe '.create_with_error!' do
    let(:upload) { create(:upload) }

    it 'creates a report with error message' do
      report = described_class.create_with_error!(upload: upload, error: 'File not found')

      expect(report.nsfw_flagged).to be false
      expect(report.scan_error).to eq('File not found')
    end

    it 'truncates long error messages' do
      long_error = 'x' * 2000
      report = described_class.create_with_error!(upload: upload, error: long_error)

      expect(report.scan_error.length).to eq(1000)
    end

    context 'when report already exists' do
      before do
        described_class.create_with_error!(upload: upload, error: 'First error')
      end

      it 'returns the existing report' do
        report = described_class.create_with_error!(upload: upload, error: 'Second error')

        expect(report.scan_error).to eq('First error')
        expect(described_class.where(upload: upload).count).to eq(1)
      end
    end
  end

  describe '.nsfw_flagged?' do
    it 'returns true when combined NSFW score >= 0.5' do
      predictions = { 'porn' => 0.30, 'sexy' => 0.15, 'hentai' => 0.10, 'neutral' => 0.40, 'drawings' => 0.05 }

      expect(described_class.nsfw_flagged?(predictions)).to be true
    end

    it 'returns false when combined NSFW score < 0.5' do
      predictions = { 'porn' => 0.10, 'sexy' => 0.10, 'hentai' => 0.10, 'neutral' => 0.60, 'drawings' => 0.10 }

      expect(described_class.nsfw_flagged?(predictions)).to be false
    end
  end

  describe '#nsfw_score' do
    subject(:report) do
      build(:anti_abuse_trust_and_safety_report,
        score_porn: 0.30, score_sexy: 0.15, score_hentai: 0.10)
    end

    it 'returns combined porn, sexy, and hentai scores' do
      expect(report.nsfw_score).to be_within(0.001).of(0.55)
    end
  end

  describe '#safe_score' do
    subject(:report) do
      build(:anti_abuse_trust_and_safety_report,
        score_neutral: 0.80, score_drawings: 0.10)
    end

    it 'returns combined neutral and drawings scores' do
      expect(report.safe_score).to eq(0.90)
    end
  end

  describe '#scanned?' do
    it 'returns true when no scan error' do
      report = build(:anti_abuse_trust_and_safety_report, scan_error: nil)

      expect(report.scanned?).to be true
    end

    it 'returns false when scan error present' do
      report = build(:anti_abuse_trust_and_safety_report, scan_error: 'Error')

      expect(report.scanned?).to be false
    end
  end

  describe '#scan_failed?' do
    it 'returns false when no scan error' do
      report = build(:anti_abuse_trust_and_safety_report, scan_error: nil)

      expect(report.scan_failed?).to be false
    end

    it 'returns true when scan error present' do
      report = build(:anti_abuse_trust_and_safety_report, scan_error: 'Error')

      expect(report.scan_failed?).to be true
    end
  end
end
