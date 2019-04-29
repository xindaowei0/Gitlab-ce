# frozen_string_literal: true

require 'spec_helper'

describe PagesDomains::CreateAcmeOrderService do
  include LetsEncryptHelpers

  let(:pages_domain) { create :pages_domain }

  let(:challenge) { ::Gitlab::LetsEncrypt::Challenge.new(acme_challenge_double) }

  let(:order_double) do
    order = Gitlab::LetsEncrypt::Order.new(acme_order_double)
    allow(order).to receive(:new_challenge).and_return(challenge)
    order
  end

  let(:lets_encrypt_client) do
    client = instance_double('Gitlab::LetsEncrypt::Client')
    allow(client).to receive(:new_order).with(pages_domain.domain)
      .and_return(order_double)

    client
  end

  let(:service) { described_class.new(pages_domain) }

  before do
    allow(::Gitlab::LetsEncrypt::Client).to receive(:new).and_return(lets_encrypt_client)
  end

  it 'saves order to database before requesting validation' do
    allow(pages_domain.acme_orders).to receive(:create!).and_call_original
    allow(challenge).to receive(:request_validation).and_call_original

    service.execute

    expect(pages_domain.acme_orders).to have_received(:create!).ordered
    expect(challenge).to have_received(:request_validation).ordered
  end

  it 'generates and saves private key' do
    service.execute

    saved_order = PagesDomainAcmeOrder.last
    expect { OpenSSL::PKey::RSA.new(saved_order.private_key) }.not_to raise_error(OpenSSL::PKey::RSAError)
  end

  it 'properly saves order attributes' do
    service.execute

    saved_order = PagesDomainAcmeOrder.last
    expect(saved_order.url).to eq(order_double.url)
    expect(saved_order.expires_at).to be_like_time(order_double.expires)
  end

  it 'properly saves challenge attributes' do
    service.execute

    saved_order = PagesDomainAcmeOrder.last
    expect(saved_order.challenge_token).to eq(challenge.token)
    expect(saved_order.challenge_file_content).to eq(challenge.file_content)
  end
end
