# frozen_string_literal: true

module Gitlab
  module Auth
    module OAuth
      # Handles the step-up authentication request phase for OAuth flow
      #
      # This module manages the initial phase of step-up authentication,
      # setting up the session state for admin mode authentication.
      module StepUpAuthBeforeRequestPhase
        class << self
          def call(env)
            return unless should_process_step_up_auth?(env)

            setup_session_state(
              session: session_from(env),
              provider: current_provider_from(env),
              scope: step_up_auth_scope_from(env)
            )
          end

          private

          def should_process_step_up_auth?(env)
            user = current_user_from(env)
            provider = current_provider_from(env)
            scope = step_up_auth_scope_from(env)
            session = session_from(env)

            return false if user.blank?
            return false if Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, user)
            return false if provider.blank?
            return false if scope.to_s != 'admin_mode'
            return false if session.nil?

            config_exists_for?(provider: provider, scope: scope)
          end

          def config_exists_for?(provider:, scope:)
            Gitlab::Auth::OAuth::StepUpAuthentication.config_exists_by_name?(
              oauth_provider_name: provider,
              scope: scope
            )
          end

          def setup_session_state(session:, provider:, scope:)
            session['omniauth_step_up_auth'] ||= {}
            session['omniauth_step_up_auth'][provider] ||= {}
            session['omniauth_step_up_auth'][provider][scope] ||= {}
            session['omniauth_step_up_auth'][provider][scope][:state] = :requested
          end

          def current_user_from(env)
            env['warden']&.user
          end

          def current_provider_from(env)
            env['omniauth.strategy']&.name
          end

          def step_up_auth_scope_from(env)
            env.dig('rack.request.query_hash', 'step_up_auth_scope')
          end

          def session_from(env)
            env['rack.session']
          end
        end
      end
    end
  end
end
