# frozen_string_literal: true

module Auth # rubocop:disable Gitlab/BoundedContexts -- following the same structure as other services
  class DpopAuthenticationService < BaseService
    def initialize(current_user, personal_access_token_plaintext, request)
      # Raise errors if these are missing
      raise ArgumentError, 'current_user is required' unless current_user.present?
      raise ArgumentError, 'personal_access_token_plaintext is required' unless personal_access_token_plaintext.present?
      raise ArgumentError, 'request is required' unless request.present?

      @user = current_user
      # Raise an error unless DpopToken.enabled_for_user?(current_user)
      unless Gitlab::Auth::DpopToken.dpop_enabled_for_user?(user)
        raise Gitlab::Auth::DpopValidationError, 'DPoP is not enabled for the user'
      end

      @personal_access_token_plaintext = personal_access_token_plaintext
      @request = request

      # Extract the raw DPoP token from the request header, and check there's only one header
      # Create a DpopToken
      token = extract_dpop_from_request!(request)
      @dpop_token = Gitlab::Auth::DpopToken.new(token)
    end

    attr_reader :dpop_token

    def execute!
      # Call unsafe_well_formed?. It will raise if there's an error.
      # Call valid_for_user_and_pat?(user, pat). It will raise if there's an error.
      dpop_token.unsafe_check_well_formed_header!
      dpop_token.valid_for_user_and_pat!(@user, @personal_access_token_plaintext)
    end

    private

    def extract_dpop_from_request!(request)
      dpop_header_value = request.headers['dpop'].presence
      unless dpop_header_value.is_a?(String) && !dpop_header_value.strip.match?(/[, ]/)
        raise Gitlab::Auth::DpopValidationError, "Multiple DPoP headers must not be present in the request"
      end

      dpop_header_value
    end
  end
end
