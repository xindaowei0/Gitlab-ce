# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Middleware::RootRedirect, feature_category: :shared do
  # rubocop:disable RSpec/VerifiedDoubles -- stub only
  let(:app) { double('app') }
  let(:middleware) { described_class.new(app) }
  let(:env) { { 'PATH_INFO' => '/' } }
  let(:settings) { double('settings', root_redirect: root_redirect_enabled) }
  let(:root_redirect_enabled) { true }
  # rubocop:enable RSpec/VerifiedDoubles

  before do
    allow(Gitlab::CurrentSettings).to receive(:current_application_settings).and_return(settings)
    allow(app).to receive(:call).and_return([302, { 'Cache-Control' => 'no-cache' }, ['body']])
  end

  context 'when accessing root path' do
    context 'when root redirect is enabled' do
      it 'changes status to 301 and updates cache control headers' do
        status, headers, body = middleware.call(env)

        expect(status).to eq(301)
        expect(headers['Cache-Control']).to eq('no-cache, no-store, must-revalidate')
        expect(body).to eq(['body'])
      end
    end

    context 'when root redirect is disabled' do
      let(:root_redirect_enabled) { false }

      it 'preserves original response' do
        status, headers, body = middleware.call(env)

        expect(status).to eq(302)
        expect(headers['Cache-Control']).to eq('no-cache')
        expect(body).to eq(['body'])
      end
    end
  end

  context 'when accessing non-root path' do
    let(:env) { { 'PATH_INFO' => '/some-path' } }

    it 'preserves original response' do
      status, headers, body = middleware.call(env)

      expect(status).to eq(302)
      expect(headers['Cache-Control']).to eq('no-cache')
      expect(body).to eq(['body'])
    end
  end

  context 'when original response has no cache control header' do
    before do
      allow(app).to receive(:call).and_return([302, {}, ['body']])
    end

    it 'adds cache control header when redirect is enabled' do
      _, headers, _ = middleware.call(env)

      expect(headers['Cache-Control']).to eq('no-cache, no-store, must-revalidate')
    end
  end
end
