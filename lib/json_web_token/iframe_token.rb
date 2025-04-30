# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- Shared ownership
module JSONWebToken
  class IframeToken < Token
    ALGORITHM = 'RS256'
    LEEWAY = 60
    SECRET_KEY = Rails.application.credentials.secret_key_base

    # def self.decode(token, secret, leeway: LEEWAY, verify_iat: false)
    #   JWT.decode(token, secret, true, leeway: leeway, verify_iat: verify_iat, algorithm: JWT_ALGORITHM)
    # end

    # def encoded
    #   JWT.encode(payload, secret, JWT_ALGORITHM, { typ: 'JWT' })
    # end

    attr_reader :key_file

    def self.decode(token, secret, leeway: LEEWAY, verify_iat: false)
      JWT.decode(token, secret, true, leeway: leeway, verify_iat: verify_iat, algorithm: JWT_ALGORITHM)
    end

    # def encoded
    #   JWT.encode(payload, secret, JWT_ALGORITHM, { typ: 'JWT' })
    # end

    # rsa_private = OpenSSL::PKey::RSA.generate(2048)
    # rsa_public = rsa_private.public_key

    # token = JWT.encode(payload, rsa_private, 'RS256')
    # puts token

    # decoded_token = JWT.decode(token, rsa_public, true, { algorithm: 'RS256' })

    # headers = { typ: 'JWT' }

    # JWT.encode(payload, key, 'RS256', headers)

    def self.encode(payload, expires_at = 24.hours.from_now)
      payload[:exp] = expires_at.to_i
      JWT.encode(payload, key, ALGORITHM)
    end

    def self.key
      # key_data = Gitlab::CurrentSettings.customers_dot_jwt_signing_key

      # key_data ||= SECRET_KEY

      # raise NoSigningKeyError unless key_data

      OpenSSL::PKey::RSA.new(2048)
    end

    # def self.decode(token)
    #   JWT.decode(token, SECRET_KEY, true, { algorithm: ALGORITHM })
    # end

    def initialize(key_file)
      super()
      @key_file = key_file
    end

    def encoded
      self.class.encode(payload, key, kid)
    end

    # private

    # def key_data
    #   @key_data ||= File.read(key_file)
    # end

    # def key
    #   @key ||= OpenSSL::PKey::RSA.new(key_data)
    # end

    # def public_key
    #   key.public_key
    # end

    # def kid
    #   # calculate sha256 from DER encoded ASN1
    #   kid = Digest::SHA256.digest(public_key.to_der)

    #   # we encode only 30 bytes with base32
    #   kid = Base32.encode(kid[0..29])

    #   # insert colon every 4 characters
    #   kid.scan(/.{4}/).join(':')
    # end
  end
end
# rubocop:enable Gitlab/BoundedContexts -- Shared ownership
