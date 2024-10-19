# frozen_string_literal:true

module Authn
  module Tokens
    class FeedToken
      def self.prefix?(plaintext)
        plaintext.start_with?(::User::FEED_TOKEN_PREFIX)
      end

      def initialize(plaintext)
        @plaintext = plaintext
      end

      def revoke!(current_user)
        revocable = User.find_by_feed_token(plaintext)
        Users::ResetFeedTokenService.new(
          current_user,
          user: revocable,
          source: :group_token_revocation_service
        ).execute
      end
    end
  end
end
