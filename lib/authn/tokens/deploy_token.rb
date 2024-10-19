# frozen_string_literal:true

module Authn
  module Tokens
    class DeployToken
      def self.prefix?(plaintext)
        plaintext.start_with?(::DeployToken::DEPLOY_TOKEN_PREFIX)
      end

      def initialize(plaintext)
        @plaintext = plaintext
      end

      def revoke!(current_user)
        revocable = ::DeployToken.find_by_token(plaintext)
        service = ::Groups::DeployTokens::RevokeService.new(
          revocable.group,
          current_user,
          { id: revocable.id }
        )
        service.source = :group_token_revocation_service
        service.execute
      end
    end
  end
end
