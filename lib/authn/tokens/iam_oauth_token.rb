# frozen_string_literal: true

module Authn
  module Tokens
    # Represents an OAuth token issued by the IAM service.
    # This class will provide an interface similar to Doorkeeper::AccessToken
    # for IAM-issued JWT tokens.
    class IamOauthToken
      Error = Class.new(StandardError)

      TokenExpiredError = Class.new(Error)
      InvalidSignatureError = Class.new(Error)
      InvalidIssuerError = Class.new(Error)
      InvalidAudienceError = Class.new(Error)
      MalformedTokenError = Class.new(Error)
      MissingClaimError = Class.new(Error)
    end
  end
end
