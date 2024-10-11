# frozen_string_literal: true

module Auth
  module DpopTokenHelper
    def generate_ath(pat)
      Base64.urlsafe_encode64(Digest::SHA256.digest(pat.token), padding: false)
    end

    def create_dpop_proof(alg, typ, kid, public_key, private_key, htu: '', htm: '', ath: nil, iat: Time.now.to_i, exp: Time.now.to_i + 300) # rubocop:disable Metrics/ParameterLists -- all params needed for edge cases
      headers = create_headers(alg, typ, public_key, kid)

      jti = SecureRandom.uuid

      payload = create_payload(
        htu: htu, htm: htm, ath: ath, iat: iat, jti: jti, exp: exp)

      JWT.encode(payload, private_key, alg, headers)
    end

    def create_headers(alg, typ, public_key, kid)
      if kid == ""
        {
          alg: alg,
          typ: typ,
          jwk: public_key
        }
      else
        {
          alg: alg,
          typ: typ,
          jwk: public_key,
          kid: kid
        }
      end
    end

    def create_payload(
      htu:, htm:, ath: nil, iat: Time.now.to_i, jti: SecureRandom.uuid,
      exp: Time.now.to_i + 300)
      if exp == ""
        {
          htu: htu,
          htm: htm,
          ath: ath,
          iat: iat,
          jti: jti
        }
      else
        {
          htu: htu,
          htm: htm,
          ath: ath,
          iat: iat,
          jti: jti,
          exp: exp
        }
      end
    end

    def create_fingerprint(key)
      Gitlab::SSHPublicKey.new(key).fingerprint_sha256
    end
  end
end
