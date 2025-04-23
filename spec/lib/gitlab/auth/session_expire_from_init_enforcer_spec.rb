# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::SessionExpireFromInitEnforcer, feature_category: :system_access do
  let(:user) { create(:user) }
  let(:request_double) { instance_double(ActionDispatch::Request) }
  let(:session) { {} }
  let(:warden) { instance_double(Warden::Proxy, request: request_double, session: session) }
  let(:opts) do
    {
      scope: :user
    }
  end

  let(:instance) { described_class.new(user, warden, opts) }

  describe '.enabled?' do
    subject(:is_enabled) { described_class.enabled? }

    it { is_expected.to be(false) }

    context 'when session_expire_from_init setting is enabled' do
      before do
        stub_application_setting(session_expire_from_init: true)
      end

      it { is_expected.to be(true) }

      context 'and session_expire_from_init FF is disabled' do
        before do
          stub_feature_flags(session_expire_from_init: false)
        end

        it { is_expected.to be(false) }
      end
    end
  end

  describe '#set_login_time' do
    subject(:set_login_time) { instance.set_login_time }

    before do
      stub_application_setting(
        session_expire_from_init: true,
        session_expire_delay: 5
      )
    end

    it 'sets signed_in_at session info', :freeze_time do
      set_login_time

      expect(session[described_class::SESSION_NAMESPACE]['signed_in_at']).to eq(Time.current.utc.to_i)
    end

    context 'when not enabled' do
      before do
        stub_application_setting(
          session_expire_from_init: false,
          session_expire_delay: 5
        )
      end

      it 'does not set signed_in_at session info' do
        set_login_time

        expect(session).to be_empty
      end
    end

    context 'when session_expire_from_init FF is disabled' do
      before do
        stub_feature_flags(session_expire_from_init: false)
      end

      it 'does not set signed_in_at session info' do
        set_login_time

        expect(session).to be_empty
      end
    end
  end

  describe '#enforce!' do
    subject(:enforce) { instance.enforce! }

    let(:devise_proxy) { instance_double(Devise::Hooks::Proxy) }

    before do
      stub_application_setting(
        session_expire_from_init: true,
        session_expire_delay: 5
      )
      allow(instance).to receive(:proxy).and_return(devise_proxy)
    end

    it 'does not throw' do
      expect { enforce }.not_to raise_error
    end

    context 'when session contains signed_in_at info', :freeze_time do
      let(:session) do
        {
          described_class::SESSION_NAMESPACE => {
            'signed_in_at' => Time.now.utc.to_i - 5.minutes - 1
          }
        }
      end

      it 'throws :warden error' do
        expect(devise_proxy).to receive(:sign_out)

        expect { enforce }.to throw_symbol(:warden)
      end

      context 'when session_expire_from_init FF is disabled' do
        before do
          stub_feature_flags(session_expire_from_init: false)
        end

        it 'does not throw :warden symbol' do
          expect(devise_proxy).not_to receive(:sign_out)

          expect { enforce }.not_to throw_symbol
        end
      end

      context 'when session has not expired yet' do
        let(:session) do
          {
            described_class::SESSION_NAMESPACE => {
              'signed_in_at' => Time.now.utc.to_i - 3.minutes
            }
          }
        end

        it 'does not throw :warden symbol' do
          expect(devise_proxy).not_to receive(:sign_out)

          expect { enforce }.not_to throw_symbol
        end
      end

      context 'when session_expire_from_init is not enabled' do
        before do
          stub_application_setting(
            session_expire_from_init: false,
            session_expire_delay: 5
          )
        end

        it 'does not throw :warden symbol' do
          expect(devise_proxy).not_to receive(:sign_out)

          expect { enforce }.not_to throw_symbol
        end
      end
    end
  end
end
