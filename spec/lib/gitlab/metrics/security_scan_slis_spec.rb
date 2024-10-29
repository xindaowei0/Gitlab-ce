# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Metrics::SecurityScanSlis, feature_category: :vulnerability_management do
  describe '.initialize_slis!' do
    before do
      allow(Gitlab::Ci::Parsers).to receive(:parsers).and_return(
        {
          codequality: ::Gitlab::Ci::Parsers::Codequality::CodeClimate,
          sast: ::Gitlab::Ci::Parsers::Security::Sast,
          secret_detection: ::Gitlab::Ci::Parsers::Security::SecretDetection,
          license_scanning: ::Gitlab::Ci::Parsers::LicenseCompliance::LicenseScanning
        }
      )
    end

    it "initializes the error rate SLI" do
      expect(Gitlab::Metrics::Sli::ErrorRate).to receive(:initialize_sli).with(:security_scan, [
        { scan_type: "sast" }, { scan_type: "secret_detection" }
      ])

      described_class.initialize_slis!
    end
  end

  describe '.error_rate' do
    it 'calls increment on security_scan metric' do
      expect(Gitlab::Metrics::Sli::ErrorRate[:security_scan]).to receive(:increment).once

      described_class.error_rate.increment(error: true, labels: {})
    end
  end
end
