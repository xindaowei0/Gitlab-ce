# frozen_string_literal: true

module Ci
  module JobToken
    module Jwt
      class Decode < Gitlab::Authz::Token::Decode
        extend ::Ci::JobToken::Jwt::Token

        def job
          decode
          subject
        rescue JWT::DecodeError, Gitlab::Graphql::Errors::ArgumentError => error
          Gitlab::ErrorTracking.track_exception(error)
          nil
        end
      end
    end
  end
end
