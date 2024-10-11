# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Auth::DpopAuthenticationService, feature_category: :system_access do
  let_it_be(:user) { create(:user) }
  let_it_be(:personal_access_token_plaintext) { 'token' }
  let_it_be(:dpop_token) do
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9." \
      "eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ." \
      "SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c"
  end

  let_it_be(:headers) do
    { "dpop" => dpop_token }
  end

  let(:request) { instance_double(ActionDispatch::Request, headers: headers) }
  let(:service) { described_class.new(user, personal_access_token_plaintext, request) }

  before do
    allow(Gitlab::Auth::DpopToken).to receive(:dpop_enabled_for_user?).with(user).and_return(true)
  end

  describe '#initialize' do
    context 'when current_user is missing' do
      it 'raises an ArgumentError' do
        expect { described_class.new(nil, personal_access_token_plaintext, request) }
          .to raise_error(ArgumentError, 'current_user is required')
      end
    end

    context 'when personal_access_token_plaintext is missing' do
      it 'raises an ArgumentError' do
        expect { described_class.new(user, nil, request) }
          .to raise_error(ArgumentError, 'personal_access_token_plaintext is required')
      end
    end

    context 'when request is missing' do
      it 'raises an ArgumentError' do
        expect { described_class.new(user, personal_access_token_plaintext, nil) }
          .to raise_error(ArgumentError, 'request is required')
      end
    end

    context 'when DPoP is not enabled for the user' do
      before do
        allow(Gitlab::Auth::DpopToken).to receive(:dpop_enabled_for_user?).with(user).and_return(false)
      end

      it 'raises a DpopValidationError' do
        expect { service }
          .to raise_error(Gitlab::Auth::DpopValidationError, 'DPoP validation error: DPoP is not enabled for the user')
      end
    end

    context 'when DPoP is enabled' do
      context 'when multiple DPoP headers are present' do
        before do
          allow(request).to receive(:headers).and_return({ 'dpop' => 'token_value, another_value' })
        end

        it 'raises a DpopValidationError' do
          expect { service }
            .to raise_error(Gitlab::Auth::DpopValidationError,
              "DPoP validation error: Multiple DPoP headers must not be present in the request")
        end
      end

      context 'when the DPoP header is missing' do
        before do
          allow(request).to receive(:headers).and_return({})
        end

        it 'raises a DpopValidationError' do
          expect { service }
            .to raise_error(Gitlab::Auth::DpopValidationError,
              "DPoP validation error: Multiple DPoP headers must not be present in the request")
        end
      end
    end
  end

  describe '#execute!' do
    before do
      allow(service).to receive(:extract_dpop_from_request!).with(request).and_return(:dpop_token)
      allow(service.dpop_token).to receive(:unsafe_check_well_formed_header!).and_return(nil)
      allow(service.dpop_token).to receive(:valid_for_user_and_pat!).and_return(nil)
    end

    it 'calls unsafe_check_well_formed_header!' do
      expect(service.dpop_token).to receive(:unsafe_check_well_formed_header!)
      service.execute!
    end

    it 'calls valid_for_user_and_pat!' do
      expect(service.dpop_token).to receive(:valid_for_user_and_pat!)
      service.execute!
    end
  end
end
