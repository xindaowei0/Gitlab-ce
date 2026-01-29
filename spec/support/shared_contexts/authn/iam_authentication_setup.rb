# frozen_string_literal: true

# IMPORTANT: This shared context must be included BEFORE any eager evaluation (subject!, let!)
# in the spec file, otherwise the cache clearing and config stubbing won't take effect in time.
RSpec.shared_context 'with IAM authentication setup' do
  let(:iam_service_url) { 'https://iam.example.com' }
  let(:iam_issuer) { iam_service_url }
  let(:iam_audience) { 'gitlab-rails' }
  let(:private_key) { OpenSSL::PKey::RSA.new(2048) }
  let(:kid) { 'test-key-id' }

  before do
    stub_iam_service_config(enabled: true, url: iam_service_url, audience: iam_audience)
    stub_iam_jwks_endpoint

    stub_application_setting(allow_local_requests_from_web_hooks_and_services: true)
  end

  def stub_iam_service_config(enabled:, url:, audience: 'gitlab')
    allow(Gitlab.config.authn.iam_service).to receive_messages(
      enabled: enabled,
      url: url,
      audience: audience
    )
  end

  def stub_iam_jwks_endpoint(public_key = private_key.public_key, url: iam_service_url, kid: self.kid)
    jwks_response = { 'keys' => [JWT::JWK.new(public_key, { use: 'sig', kid: kid }).export] }

    stub_request(:get, "#{url}/.well-known/jwks.json")
      .to_return(status: 200, body: jwks_response.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_jwks_endpoint_connection_error(url:, error:)
    stub_request(:get, "#{url}/.well-known/jwks.json").to_raise(error)
  end

  def create_iam_jwt(user:, issuer:, private_key:, kid:, **options)
    scopes = options.fetch(:scopes, [])
    expires_at = options.fetch(:expires_at, 1.hour.from_now)
    issued_at = options.fetch(:issued_at, Time.current)
    aud = options.fetch(:aud, iam_audience)
    sub = options.fetch(:sub, user.id.to_s)
    jti = options.fetch(:jti, SecureRandom.uuid)
    exclude_claims = options.fetch(:exclude_claims, [])
    extra_headers = options.fetch(:extra_headers, {})
    algorithm = options.fetch(:algorithm, 'RS256')

    payload = {
      sub: sub,
      jti: jti,
      iat: issued_at.to_i,
      exp: expires_at.to_i,
      iss: issuer,
      aud: aud,
      scope: scopes
    }

    exclude_claims.each { |claim| payload.delete(claim.to_sym) }

    headers = { kid: kid }.merge(extra_headers)
    JWT.encode(payload, private_key, algorithm, headers)
  end

  def stub_iam_jwks_key_rotation(old_key:, new_key:, url: nil, old_kid: nil, new_kid: nil)
    url ||= iam_service_url
    old_kid ||= kid
    new_kid ||= kid

    old_jwks = { 'keys' => [JWT::JWK.new(old_key.public_key, { use: 'sig', kid: old_kid }).export] }
    new_jwks = { 'keys' => [JWT::JWK.new(new_key.public_key, { use: 'sig', kid: new_kid }).export] }

    # Simulate key rotation: first call returns old key only, second call returns new key
    # This tests the scenario where a new kid is not found, triggering a JWKS refresh
    stub_request(:get, "#{url}/.well-known/jwks.json")
      .to_return(
        { status: 200, body: old_jwks.to_json, headers: { 'Content-Type' => 'application/json' } },
        { status: 200, body: new_jwks.to_json, headers: { 'Content-Type' => 'application/json' } }
      )
  end
end
