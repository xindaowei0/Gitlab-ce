# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabDuoSetup do
  describe '.configure!' do
    before do
      allow(described_class).to receive(:activate_cloud_license)
      allow(described_class).to receive(:enabled?).with('HAS_ADD_ON').and_return(false)
      allow(described_class).to receive(:enabled?).with('ASSIGN_SEATS').and_return(false)
    end

    it 'activates cloud license' do
      described_class.configure!
      expect(described_class).to have_received(:activate_cloud_license)
    end

    context 'when HAS_ADD_ON is enabled' do
      before do
        allow(described_class).to receive(:enabled?).with('HAS_ADD_ON').and_return(true)
        allow(described_class).to receive(:generate_service_access_token)
        allow(described_class).to receive(:verify_service_access_token)
        allow(described_class).to receive(:assign_duo_seat_to_admin)
      end

      it 'generates and verifies service access token' do
        described_class.configure!
        expect(described_class).to have_received(:generate_service_access_token)
        expect(described_class).to have_received(:verify_service_access_token)
      end

      it 'assigns duo seat to admin if ASSIGN_SEATS is enabled' do
        allow(described_class).to receive(:enabled?).with('ASSIGN_SEATS').and_return(true)
        described_class.configure!
        expect(described_class).to have_received(:assign_duo_seat_to_admin)
      end
    end
  end

  describe '.activate_cloud_license' do
    let(:activation_code) { 'valid_activation_code' }
    let(:service) { instance_double(GitlabSubscriptions::ActivateService) }

    before do
      allow(ENV).to receive(:fetch).with('QA_EE_ACTIVATION_CODE').and_return(activation_code)
      stub_const('GitlabSubscriptions', Module.new)
      stub_const('GitlabSubscriptions::ActivateService', Class.new)
      allow(GitlabSubscriptions::ActivateService).to receive(:new).and_return(service)
    end

    context 'when activation is successful' do
      before do
        allow(service).to receive(:execute).with(activation_code).and_return(success: true)
      end

      it 'logs success message' do
        expect do
          described_class.send(:activate_cloud_license)
        end.to output(/Cloud license activation successful/).to_stdout
      end
    end

    context 'when activation fails' do
      before do
        allow(service).to receive(:execute).with(activation_code).and_return(success: false, errors: ['Error message'])
      end

      it 'raises LicenseActivationError' do
        expect do
          described_class.send(:activate_cloud_license)
        end.to raise_error(GitlabDuoSetup::LicenseActivationError, 'Error message')
      end
    end
  end

  describe '.generate_service_access_token' do
    let(:license) { instance_double(License, id: 1) }

    before do
      stub_const('License', Class.new do
        def self.current
          # an empty method is enough for RSpec to see it exists
        end
      end)

      license_double = instance_double(License, id: 1)
      allow(License).to receive(:current).and_return(license_double)

      stub_const('CloudConnector', Module.new)
      stub_const('CloudConnector::SyncServiceTokenWorker', Class.new do
        def self.perform_async(*_args)
          # Mock implementation
        end
      end)

      allow(CloudConnector::SyncServiceTokenWorker).to receive(:perform_async)
    end

    it 'enqueues SyncServiceTokenWorker' do
      described_class.send(:generate_service_access_token)
      expect(CloudConnector::SyncServiceTokenWorker).to have_received(:perform_async).with(license_id: license.id)
    end
  end
end
