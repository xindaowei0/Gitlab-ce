# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'validate IAM Auth Service config', feature_category: :system_access do
  include StubENV

  let(:dev_message) do
    "\nMake sure your development environment is up to date.\nFor example, on GDK, run: gdk update\n"
  end

  let(:rails_configuration) { Rails::Application::Configuration.new(Rails.root) }
  let(:valid_iam_auth_service_config) do
    {
      url: 'http://localhost:8084',
      issuer: 'http://localhost:8084',
      audience: 'gitlab-rails'
    }
  end

  subject(:validate_config) do
    load Rails.root.join('config/initializers/validate_iam_service_config.rb')
  end

  before do
    allow(Rails.application).to receive(:config).and_return(rails_configuration)
  end

  context 'when IAM Auth Service is correctly configured' do
    before do
      stub_config(iam_auth_service: { enabled: true }.merge(valid_iam_auth_service_config))
    end

    it 'does not raise exception' do
      expect { validate_config }.not_to raise_error
    end
  end

  context 'when IAM Auth Service is not configured' do
    before do
      stub_config(iam_auth_service: { enabled: false })
    end

    it 'does not raise exception' do
      expect { validate_config }.not_to raise_error
    end
  end

  context 'when configuration is invalid' do
    context 'when IAM Auth Service is enabled but URL is not set' do
      before do
        stub_config(iam_auth_service: { enabled: true }.merge(valid_iam_auth_service_config).merge(url: ''))
      end

      it 'raises exception about missing URL' do
        expect { validate_config }.to raise_error("IAM Auth Service URL is not set.#{dev_message}")
      end

      context 'when not dev environment' do
        before do
          stub_rails_env('production')
        end

        it 'raises exception about missing URL' do
          expect { validate_config }.to raise_error("IAM Auth Service URL is not set.")
        end
      end
    end

    context 'when IAM Auth Service is enabled but issuer is not set' do
      before do
        stub_config(iam_auth_service: { enabled: true }.merge(valid_iam_auth_service_config).merge(issuer: ''))
      end

      it 'raises exception about missing issuer' do
        expect { validate_config }.to raise_error("IAM Auth Service Issuer is not set.#{dev_message}")
      end
    end

    context 'when IAM Auth Service is enabled but audience is not set' do
      before do
        stub_config(iam_auth_service: { enabled: true }.merge(valid_iam_auth_service_config).merge(audience: ''))
      end

      it 'raises exception about missing audience' do
        expect { validate_config }.to raise_error("IAM Auth Service Audience is not set.#{dev_message}")
      end
    end

    context 'when IAM Auth Service is enabled but issuer does not have scheme' do
      before do
        stub_config(iam_auth_service: { enabled: true }
                                        .merge(valid_iam_auth_service_config)
                                        .merge(issuer: 'localhost:8084'))
      end

      it 'raises exception about invalid issuer' do
        expect { validate_config }.to raise_error(/IAM Auth Service Issuer must include a (scheme|host)/)
      end
    end

    context 'in production environment' do
      before do
        stub_rails_env('production')
      end

      context 'when issuer uses HTTP instead of HTTPS' do
        before do
          stub_config(iam_auth_service: { enabled: true }.merge(valid_iam_auth_service_config))
        end

        it 'logs a warning but does not raise exception' do
          expect(Gitlab::AppLogger).to receive(:warn).with(
            message: 'IAM Auth Service Issuer should use HTTPS in production',
            issuer: 'http://localhost:8084',
            scheme: 'http'
          )

          expect { validate_config }.not_to raise_error
        end
      end
    end
  end
end
