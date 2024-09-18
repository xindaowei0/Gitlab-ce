# frozen_string_literal: true

module QA
  module CE
    module Strategy
      extend self

      # Perform global setup
      #
      # @return [Boolean] returns true if hooks were performed successfully
      def perform_before_hooks
        if QA::Runtime::Env.admin_personal_access_token.present?
          QA::Resource::PersonalAccessTokenCache.set_token_for_username(
            QA::Runtime::User.admin_username,
            QA::Runtime::Env.admin_personal_access_token
          )
        end

        if QA::Runtime::Env.personal_access_token.present? && QA::Runtime::Env.user_username.present?
          QA::Resource::PersonalAccessTokenCache.set_token_for_username(
            QA::Runtime::Env.user_username,
            QA::Runtime::Env.personal_access_token
          )
        end

        QA::Runtime::Logger.info("Using Browser: #{QA::Runtime::Env.browser}")

        if QA::Runtime::Env.use_selenoid?
          QA::Runtime::Logger.info("Using Selenoid Browser version: #{QA::Runtime::Env.selenoid_browser_version}")
        end

        if Runtime::Env.rspec_retried?
          Runtime::Logger.info('Skipping global hooks due to retry process')
          return false
        end

        # Perform app readiness check before continuing with the whole test suite
        QA::Runtime::Logger.info("Performing sanity check for environment!")
        QA::Tools::ReadinessCheck.validate!(wait: 60)

        if QA::Runtime::Env.allow_local_requests?
          Runtime::ApplicationSettings.set_application_settings(allow_local_requests_from_web_hooks_and_services: true)
        end

        true
      end
    end
  end
end
