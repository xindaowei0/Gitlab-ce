# frozen_string_literal: true

module Security
  module SecretDetection
    class OauthApplication < ::Doorkeeper::Application
      # Used to find multiple tokens (by their hashed value)
      scope :with_token_digests, ->(hashed_tokens) do
        return none if hashed_tokens.blank?

        where(secret: hashed_tokens)
      end

      # Hashes raw token
      def self.encode(raw_token_value)
        ::Gitlab::DoorkeeperSecretStoring::Token::Pbkdf2Sha512.transform_secret(raw_token_value)
      end
    end
  end
end
