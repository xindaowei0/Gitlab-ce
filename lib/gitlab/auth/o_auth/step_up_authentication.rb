# frozen_string_literal: true

# TODO: This module should be in Gitlab::Auth::OIDC
# This module is a mess, needs refactoring
module Gitlab
  module Auth
    module OAuth
      # Handles step-up authentication configuration and validation for OAuth providers
      #
      # This module manages the configuration and validation of step-up authentication
      # requirements for OAuth providers, particularly focusing on admin mode access.
      module StepUpAuthentication
        class << self
          # Checks if step-up authentication is required for admin mode
          #
          # @return [Boolean] true if any OAuth provider requires step-up auth for admin mode
          def required_for_admin_mode?
            oauth_providers.any? do |provider|
              config_exists_by_name?(oauth_provider_name: provider, scope: :admin_mode)
            end
          end

          # Verifies if step-up authentication is completed for admin mode
          #
          # @param session [Hash] the session hash containing authentication state
          # @return [Boolean] true if step-up authentication is authenticated
          def authenticated_for_admin_mode?(session)
            return unless session[:omniauth_step_up_auth]

            session[:omniauth_step_up_auth].any? do |_, auth_state|
              auth_state&.dig(:admin_mode, :state) == :authenticated
            end
          end

          # Checks if step-up authentication configuration exists for an OAuth object
          #
          # @param oauth  the OAuth object to check
          # @param scope [Symbol] the scope to check configuration for (default: :admin_mode)
          # @return [Boolean] true if configuration exists
          def config_exists?(oauth:, scope: :admin_mode)
            config_exists_by_name?(oauth_provider_name: oauth.provider, scope: scope)
          end

          # Checks if step-up authentication configuration exists for a provider name
          #
          # @param oauth_provider_name [String] the name of the OAuth provider
          # @param scope [Symbol] the scope to check configuration for (default: :admin_mode)
          # @return [Boolean] true if configuration exists
          def config_exists_by_name?(oauth_provider_name:, scope: :admin_mode)
            has_required_claims?(oauth_provider_name, scope) ||
              has_included_claims?(oauth_provider_name, scope)
          end

          # Validates if all step-up authentication conditions are met
          #
          # @param oauth [OAuth2::AccessToken] the OAuth object to validate
          # @param scope [Symbol] the scope to validate conditions for (default: :admin_mode)
          # @return [Boolean] true if all conditions are fulfilled
          def conditions_fulfilled?(oauth:, scope: :admin_mode)
            included_conditions_fulfilled?(oauth: oauth, scope: scope) ||
              required_conditions_fulfilled?(oauth: oauth, scope: scope)
          end

          # Retrieves required conditions for ID token claims
          #
          # @param provider_name [String] the name of the OAuth provider
          # @param scope [Symbol] the scope to get conditions for
          # @return [Hash, nil] the required conditions or nil if not configured
          def get_id_token_claims_required_conditions(provider_name, scope)
            dig_provider_config(provider_name, scope, 'required')
          end

          # Retrieves included conditions for ID token claims
          #
          # @param provider_name [String] the name of the OAuth provider
          # @param scope [Symbol] the scope to get conditions for
          # @return [Hash, nil] the included conditions or nil if not configured
          def get_id_token_claims_included_conditions(provider_name, scope)
            dig_provider_config(provider_name, scope, 'included')
          end

          private

          def dig_provider_config(provider_name, scope, claim_type)
            config_oauth_provider(provider_name)&.dig(
              'step_up_auth',
              scope.to_s,
              'id_token',
              claim_type
            )
          end

          def config_oauth_provider(provider_name)
            Gitlab::Auth::OAuth::Provider.config_for(provider_name)
          end

          def included_conditions_fulfilled?(oauth:, scope: :admin_mode)
            conditions = get_id_token_claims_included_conditions(oauth.provider, scope)
            return false if conditions.blank?

            raw_info = oauth.extra.raw_info.presence || {}
            conditions.all? do |claim_key, included_value|
              raw_info_value = raw_info[claim_key]
              raw_info_value.present? && raw_info_value.in?(Array.wrap(included_value))
            end
          end

          def required_conditions_fulfilled?(oauth:, scope: :admin_mode)
            conditions = get_id_token_claims_required_conditions(oauth.provider, scope)
            return false if conditions.blank?

            raw_info = oauth.extra.raw_info.presence || {}
            raw_info >= conditions
          end

          def has_required_claims?(provider_name, scope)
            get_id_token_claims_required_conditions(provider_name, scope).present?
          end

          def has_included_claims?(provider_name, scope)
            get_id_token_claims_included_conditions(provider_name, scope).present?
          end

          def oauth_providers
            Gitlab::Auth::OAuth::Provider.providers || []
          end
        end
      end
    end
  end
end
