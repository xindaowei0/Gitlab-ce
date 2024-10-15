# frozen_string_literal: true

# Shared concern for controllers to handle testing an integration
# at project, group and instance-levels.
#
module Integrations
  module ControllerWithTest
    extend ActiveSupport::Concern

    included do
      feature_category :integrations
      urgency :low, [:test]

      before_action :integration, only: :test
      before_action :ensure_integration_enabled, only: :test

      before_action -> { check_test_rate_limit! }, only: :test
    end

    def test
      if integration.testable?
        render json: integration_test_response, status: :ok
      else
        render json: {}, status: :not_found
      end
    end

    def integration_test_response
      integration.assign_attributes(integration_params[:integration])

      unless integration.valid?
        return {
          error: true,
          message: _('Validations failed.'),
          service_response: integration.errors.full_messages.join(', '),
          test_failed: false
        }
      end

      result = if integration.project_level? || integration.group_level?
                 test_service.new(integration, current_user, params.permit(:event)[:event]).execute
               else
                 {}
               end

      unless result[:success]
        return {
          error: true,
          message: s_('Integrations|Connection failed. Check your integration settings.'),
          service_response: result[:result].to_s,
          test_failed: true
        }
      end

      result[:data].presence || {}
    rescue *Gitlab::HTTP::HTTP_ERRORS => e
      {
        error: true,
        message: s_('Integrations|Connection failed. Check your integration settings.'),
        service_response: e.message,
        test_failed: true
      }
    end

    def check_test_rate_limit!
      scope = [integration.parent, current_user].compact

      check_rate_limit!(:integration_test, scope: scope) do
        render json: {
          error: true,
          message: _('This endpoint has been requested too many times. Try again later.')
        }, status: :ok
      end
    end
  end
end
