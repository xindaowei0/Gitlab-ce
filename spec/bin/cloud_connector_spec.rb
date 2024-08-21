# frozen_string_literal: true
require 'spec_helper'

RSpec.describe 'bin/cloud_connector' do
  let(:options) { { debug: false, output_file: nil, username: nil, skips: [] } }
  let(:health_check) { described_class.new(options) }

  describe '#initialize' do
    context 'when username is provided' do
      let(:options) { super().merge(username: 'test_user') }

      it 'validates the username' do
        allow(User).to receive(:find_by).with(username: 'test_user').and_return(nil)
        expect { health_check }.to raise_error(SystemExit)
      end

      it 'logs a debug message when username is found' do
        user = double('User')
        allow(User).to receive(:find_by).with(username: 'test_user').and_return(user)
        expect(health_check).to receive(:log_debug).with("Username 'test_user' found.")
        health_check
      end
    end
  end

  describe '#perform_check' do
    it 'runs all checks by default' do
      expect(health_check).to receive(:check_access_data)
      expect(health_check).to receive(:check_token)
      expect(health_check).to receive(:check_license)
      expect(health_check).to receive(:check_host).with(CloudConnector::HealthCheck::CLOUD_CONNECTOR_URL)
      expect(health_check).to receive(:check_host).with(CloudConnector::HealthCheck::CUSTOMERS_DOT_URL)
      expect(health_check).to receive(:check_access_to_features)
      expect(health_check).to receive(:check_end_to_end)
      health_check.perform_check
    end

    context 'when checks are skipped' do
      let(:options) { super().merge(skips: %i[access_data token]) }

      it 'skips the specified checks' do
        expect(health_check).not_to receive(:check_access_data)
        expect(health_check).not_to receive(:check_token)
        expect(health_check).to receive(:check_license)
        expect(health_check).to receive(:check_host).twice
        expect(health_check).to receive(:check_access_to_features)
        expect(health_check).to receive(:check_end_to_end)
        health_check.perform_check
      end
    end
  end

  describe '#check_access_data' do
    it 'logs failure when access data is missing' do
      allow(CloudConnector::Access).to receive(:last).and_return(nil)
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::MISSING_ACCESS_DATA_TEXT)
      health_check.perform_check
    end

    it 'logs success when access data is present and up-to-date' do
      access_record = double('Access', updated_at: Time.current, data: { key: 'value' })
      allow(CloudConnector::Access).to receive(:last).and_return(access_record)
      allow(Time).to receive(:current).and_return(Time.current)

      expect(health_check).to receive(:log_debug).with("AccessData - data is up-to-date")
      expect(health_check).to receive(:log_debug).with("AccessData - updated_at: #{access_record.updated_at}")
      expect(health_check).to receive(:log_debug).with("AccessData - data: {\n  \"key\": \"value\"\n}")
      expect(health_check).to receive(:success).with("Subscription synchronized successfully.")
      health_check.perform_check
    end

    it 'logs failure when access data is stale' do
      access_record = double('Access', updated_at: Time.current - 3.days, data: { key: 'value' })
      allow(CloudConnector::Access).to receive(:last).and_return(access_record)
      allow(Time).to receive(:current).and_return(Time.current)

      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::STALE_ACCESS_DATA_TEXT)
      health_check.perform_check
    end
  end

  describe '#check_token' do
    it 'logs failure when token is missing' do
      allow(CloudConnector::ServiceAccessToken).to receive(:last).and_return(nil)
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::MISSING_ACCESS_TOKEN_TEXT)
      health_check.perform_check
    end

    it 'logs failure when token is expired' do
      token = double('ServiceAccessToken', expired?: true)
      allow(CloudConnector::ServiceAccessToken).to receive(:last).and_return(token)
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::EXPIRED_ACCESS_TOKEN_TEXT)
      health_check.perform_check
    end

    it 'logs success when token is valid' do
      token = double('ServiceAccessToken', expired?: false, token: 'dummy.jwt.token')
      allow(CloudConnector::ServiceAccessToken).to receive(:last).and_return(token)
      allow(JWT).to receive(:decode).and_return([{ 'aud' => ['audience'], 'iss' => 'issuer', 'gitlab_realm' => 'realm', 'scopes' => ['scope'], 'exp' => (Time.now + 1.day).to_i }])

      expect(health_check).to receive(:success).with("Access Credentials are correct.")
      health_check.perform_check
    end

    it 'logs debug information when debug mode is enabled' do
      token = double('ServiceAccessToken', expired?: false, token: 'dummy.jwt.token')
      allow(CloudConnector::ServiceAccessToken).to receive(:last).and_return(token)
      allow(JWT).to receive(:decode).and_return([{ 'aud' => ['audience'], 'iss' => 'issuer', 'gitlab_realm' => 'realm', 'scopes' => ['scope'], 'exp' => (Time.now + 1.day).to_i }])
      health_check = described_class.new(options.merge(debug: true))

      expect(health_check).to receive(:log_debug).with("Token audience: audience")
      expect(health_check).to receive(:log_debug).with("Token issuer: issuer")
      expect(health_check).to receive(:log_debug).with("Token gitlab_realm: realm")
      expect(health_check).to receive(:log_debug).with("Token scopes: :scope")
      expect(health_check).to receive(:log_debug).with("Token expiration day: #{Time.at((Time.now + 1.day).to_i)}")
      expect(health_check).to receive(:log_debug).with("Token expired: false")
      health_check.perform_check
    end
  end

  describe '#check_license' do
    it 'logs failure when license is missing' do
      allow(License).to receive(:current).and_return(nil)
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::MISSING_LICENSE_TEXT)
      health_check.perform_check
    end

    it 'logs failure when license is invalid' do
      license = double('License', online_cloud_license?: false, grace_period_expired?: true, trial?: true, expires_at: nil, plan: 'ultimate')
      allow(License).to receive(:current).and_return(license)

      expect(health_check).to receive(:log_debug).with('License is not an online cloud license')
      expect(health_check).to receive(:log_debug).with('License grace period has been expired')
      expect(health_check).to receive(:log_debug).with("License can't be on trial")
      expect(health_check).to receive(:log_debug).with('License has no expiration date')
      expect(health_check).to receive(:log_debug).with("License is on #{license.plan} plan.")
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::WRONG_LICENSE_TEXT)
      health_check.perform_check
    end

    it 'logs success when license is valid' do
      license = double('License', online_cloud_license?: true, grace_period_expired?: false, trial?: false, expires_at: Time.now + 1.year, plan: 'ultimate')
      allow(License).to receive(:current).and_return(license)

      expect(health_check).to receive(:log_debug).with("License is on #{license.plan} plan.")
      expect(health_check).to receive(:success).with("License is valid.")
      health_check.perform_check
    end
  end

  describe '#check_host' do
    it 'logs success when host is reachable' do
      allow(TCPSocket).to receive(:new).and_return(true)
      expect(health_check).to receive(:success).with(CloudConnector::HealthCheck::HOST_REACHABLE_TEXT % { host: 'cloud.gitlab.com' })
      health_check.perform_check
    end

    it 'logs failure when host is unreachable' do
      allow(TCPSocket).to receive(:new).and_raise(Errno::ENETUNREACH)
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::HOST_UNREACHABLE_TEXT % { host: 'cloud.gitlab.com' })
      health_check.perform_check
    end

    it 'logs debug information when connection fails and debug mode is enabled' do
      allow(TCPSocket).to receive(:new).and_raise(StandardError.new('Connection error'))
      health_check = described_class.new(options.merge(debug: true))

      expect(health_check).to receive(:log_debug).with(CloudConnector::HealthCheck::CONNECTION_FAILED_DEBUG_TEXT % { host: 'cloud.gitlab.com', error: 'Connection error' })
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::CONNECTION_FAILED_TEST % { host: 'cloud.gitlab.com' })
      health_check.perform_check
    end
  end

  describe '#check_access_to_features' do
    let(:service) { double('Service', cut_off_date: nil, purchased?: true, free_access?: false) }

    it 'logs success when service is accessible' do
      allow(CloudConnector::AvailableServices).to receive(:available_services).and_return({ 'service_name' => service })
      allow(service).to receive(:allowed_for?).and_return(true)

      expect(health_check).to receive(:success).with(CloudConnector::HealthCheck::SERVICE_HAS_ACCESS_TEXT % { service_name: 'service_name' })
      health_check.perform_check
    end

    it 'logs failure when service is not accessible' do
      allow(CloudConnector::AvailableServices).to receive(:available_services).and_return({ 'service_name' => service })
      allow(service).to receive(:allowed_for?).and_return(false)

      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::SERVICE_HAS_NO_ACCESS_TEXT % { service_name: 'service_name' })
      health_check.perform_check
    end
  end

  describe '#check_end_to_end' do
    let(:ai_gateway_client) { double('Gitlab::Llm::AiGateway::CodeSuggestionsClient', test_completion: nil) }

    before do
      allow(::Gitlab::Llm::AiGateway::CodeSuggestionsClient).to receive(:new).and_return(ai_gateway_client)
    end

    it 'logs success when end-to-end check passes' do
      allow(ai_gateway_client).to receive(:test_completion).and_return(nil)
      expect(health_check).to receive(:success).with(CloudConnector::HealthCheck::TEST_COMPLETIONS_TEXT)
      health_check.perform_check
    end

    it 'logs failure when end-to-end check fails' do
      allow(ai_gateway_client).to receive(:test_completion).and_return('Error message')
      expect(health_check).to receive(:failure).with(CloudConnector::HealthCheck::TEST_COMPLETIONS_ERROR_TEXT % { error: 'Error message' })
      health_check.perform_check
    end
  end
end
