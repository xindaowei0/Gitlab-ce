# frozen_string_literal: true

module LetsEncryptHelpers
  NEW_NONCE_URL = 'https://acme-staging-v02.api.letsencrypt.org/acme/new-nonce'

  def stub_directory
    response = File.read(Rails.root + 'spec/fixtures/lets_encrypt/directory.json')
    stub_request(:get, ::Gitlab::LetsEncrypt::STAGING_DIRECTORY_URL)
      .to_return(status: 200, body: response, headers: {})

    stub_request(:head, NEW_NONCE_URL)
      .to_return(status: 200, body: "", headers: {})
  end

  def stub_new_account
    response = File.read(Rails.root + 'spec/fixtures/lets_encrypt/new_account.json')
    headers = { "location" => "https://acme-staging-v02.api.letsencrypt.org/acme/acct/9012552" }
    stub_request(:post, "https://acme-staging-v02.api.letsencrypt.org/acme/new-acct")
      .to_return(status: 200, body: response, headers: headers)
  end

  def stub_lets_encrypt_client_init
    stub_directory
    stub_new_account
  end
end
