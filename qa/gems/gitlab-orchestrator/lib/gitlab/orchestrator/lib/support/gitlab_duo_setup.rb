# frozen_string_literal: true

require 'active_support/core_ext/object/blank'

class GitlabDuoSetup
  LicenseActivationError = Class.new(StandardError)

  class << self
    def configure!
      puts "=== GitLab Duo Configuration Starting ==="
      puts "Environment: QA_EE_ACTIVATION_CODE=#{ENV['QA_EE_ACTIVATION_CODE'] ? 'SET' : 'NOT SET'}"
      puts "Environment: HAS_ADD_ON=#{ENV['HAS_ADD_ON']}"
      puts "Environment: ASSIGN_SEATS=#{ENV['ASSIGN_SEATS']}"
      $stdout.flush

      begin
        activate_cloud_license
        puts "✓ License activated successfully"
      rescue => e
        puts "✗ License activation failed: #{e.message}"
        puts e.backtrace.first(5).join("\n")
        raise
      end

      if defined?(::License)
        puts "License: #{::License.current&.plan || 'No license'}"
      else
        puts "License: Not in Rails context"
      end

      $stdout.flush

      return unless enabled?('HAS_ADD_ON')

      begin
        generate_service_access_token
        puts "✓ Service access token generation initiated"
      rescue => e
        puts "✗ Service access token generation failed: #{e.message}"
        puts e.backtrace.first(5).join("\n")
        raise
      end

      if defined?(::CloudConnector)
        puts "Service access tokens: #{::CloudConnector::ServiceAccessToken.active.count}"
      else
        puts "Service access tokens: Not in Rails context"
      end

      $stdout.flush

      begin
        verify_service_access_token(timeout: 30, check_interval: 2)
        puts "✓ Service access token verification completed"
      rescue => e
        puts "✗ Service access token verification failed: #{e.message}"
        puts e.backtrace.first(5).join("\n")
        raise
      end

      if enabled?('ASSIGN_SEATS')
        begin
          assign_duo_seat_to_admin
          puts "✓ Duo seat assignment completed"
        rescue => e
          puts "✗ Duo seat assignment failed: #{e.message}"
          puts e.backtrace.first(5).join("\n")
          raise
        end
      end

      puts "=== GitLab Duo Configuration Completed Successfully ==="
    end

    private

    def activate_cloud_license
      puts "Activating cloud license..."
      activation_code = ENV.fetch('QA_EE_ACTIVATION_CODE') do
        raise ArgumentError, 'QA_EE_ACTIVATION_CODE environment variable is not set'
      end

      result = ::GitlabSubscriptions::ActivateService.new.execute(activation_code)

      if result[:success]
        puts 'Cloud license activation successful'
      else
        error_message = Array(result[:errors]).join(' ')
        puts "Cloud license activation failed: #{error_message}"
        raise LicenseActivationError, error_message
      end
    end

    def generate_service_access_token
      puts 'Generating service access token...'

      ::CloudConnector::SyncServiceTokenWorker.perform_async(license_id: License.current.id)
    end

    def token_count
      ::CloudConnector::ServiceAccessToken.active.count
    end

    def verify_service_access_token(timeout: 90, check_interval: 10)
      puts 'Waiting for service access token to be available...'
      start_time = Time.now

      loop do
        return if token_count&.positive?

        if Time.now - start_time > timeout
          raise ServiceAccessTokenError, "Service access token not available after #{timeout} seconds"
        end

        puts "Token not found, waiting #{check_interval} seconds..."
        sleep check_interval
      end
    end

    def assign_duo_seat_to_admin
      result = ::GitlabSubscriptions::UserAddOnAssignments::SelfManaged::CreateService.new(
        add_on_purchase: add_on_purchase, user: admin
      ).execute

      if result.is_a?(ServiceResponse) && result[:status] == :success
        puts 'Seat assignment for admin successful'
      else
        puts 'Seat assignment for admin failed!'

        error = result.is_a?(ServiceResponse) ? result[:message] : result
        puts error
      end
    end

    def enabled?(key, default: nil)
      ENV.fetch(key, default) == 'true'
    end

    def find_add_on_purchase(add_on:)
      GitlabSubscriptions::AddOnPurchase.find_by(add_on: add_on)
    end

    def duo_pro_add_on
      return nil unless GitlabSubscriptions::AddOn.respond_to?(:code_suggestions)

      find_add_on_purchase(add_on: GitlabSubscriptions::AddOn.code_suggestions.last)
    end

    def duo_enterprise_add_on
      return nil unless GitlabSubscriptions::AddOn.respond_to?(:duo_enterprise)

      find_add_on_purchase(add_on: GitlabSubscriptions::AddOn.duo_enterprise.last)
    end

    def admin
      User.find_by(username: 'root')
    end

    def add_on_purchase
      if duo_enterprise_add_on.present?
        puts 'Assigning Duo Enterprise seat to admin...'
        duo_enterprise_add_on
      else
        puts 'Assigning Duo Pro seat to admin...'
        duo_pro_add_on
      end
    end
  end
end

GitlabDuoSetup.configure! if $PROGRAM_NAME == __FILE__
