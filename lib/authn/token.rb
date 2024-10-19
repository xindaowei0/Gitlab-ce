# frozen_string_literal:true

module Authn
  class Token
    Error = Class.new(StandardError)
    TOKEN_TYPES = [
      ::Authn::Tokens::PersonalAccessToken,
      ::Authn::Tokens::DeployToken,
      ::Authn::Tokens::FeedToken
    ].freeze

    def initialize(plaintext)
      @plaintext = plaintext
    end

    def revoke!(current_user)
      revocable = discover(plaintext)
      raise ::Authn::Token::Error, "Not Found" if revocable.blank?

      revocable.revoke!(current_user)
    end

    private

    attr_reader :plaintext

    def discover(plaintext)
      token_class = TOKEN_TYPES.find do |token_type|
        token_type.prefix?(plaintext)
      end
      token_class&.new(plaintext)
    end
  end
end
