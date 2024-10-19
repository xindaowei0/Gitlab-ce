# frozen_string_literal:true

module Authn
  module Tokens
    class PersonalAccessToken
      def self.prefix?(plaintext)
        plaintext.start_with?(
          ::PersonalAccessToken.token_prefix,
          ApplicationSetting.defaults[:personal_access_token_prefix]
        )
      end

      def initialize(plaintext)
        @plaintext = plaintext
      end

      def revoke!(current_user)
        revocable = ::PersonalAccessToken.find_by_token(@plaintext)
        ::PersonalAccessTokens::RevokeService.new(
          current_user,
          token: revocable,
          source: :group_token_revocation_service
        ).execute
      end
    end
  end
end
