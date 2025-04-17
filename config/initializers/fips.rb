# frozen_string_literal: true

Labkit::FIPS.enable_fips_mode! if Gitlab::FIPS.enabled?

# This is to support FIPS 140-3 standards as FIPS 140-3 requires the length of the salt to be at least 32 bytes.
if Gitlab::FIPS.enabled?
  config.action_dispatch.signed_cookie_salt = "authenticated encrypted cookie fips"
  config.action_dispatch.authenticated_encrypted_cookie_salt = "authenticated encrypted cookie fips"
end
