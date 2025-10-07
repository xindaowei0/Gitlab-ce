# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Authn::EmailOtpEnrollment, feature_category: :system_access do
  let(:email_otp_required_after) { Time.current }
  let(:user) { create(:user, email_otp_required_after: email_otp_required_after) }
  let(:group_require_two_factor_authentication) { false }
  let(:group) { create(:group, require_two_factor_authentication: group_require_two_factor_authentication) }

  before do
    # Adding a user to a group with 2FA requirement triggers
    # side-effects that we want to ensure are accounted for.
    # Otherwise, we skip #reload for spec performance.
    group.add_developer(user)
    user.reload if group_require_two_factor_authentication
  end

  describe '#can_modify_email_otp_enrollment?' do
    subject { user.can_modify_email_otp_enrollment? }

    it 'returns true when no restriction exists' do
      allow(user).to receive(:email_otp_enrollment_restriction).and_return(nil)
      is_expected.to be true
    end

    it 'returns false when restriction exists' do
      allow(user).to receive(:email_otp_enrollment_restriction).and_return(:some_restriction)
      is_expected.to be false
    end
  end

  describe '#email_otp_enrollment_restriction' do
    subject { user.email_otp_enrollment_restriction }

    # By default the user is unrestricted and can opt in and out of
    # Email-based OTP
    it { is_expected.to be_nil }

    context 'when user has email OTP required and has other MFA enabled' do
      before do
        allow(user).to receive(:two_factor_enabled?).and_return(true)
      end

      # No restrictions
      it { is_expected.to be_nil }
    end

    context 'when user uses an external authenticator and has no GitLab password' do
      before do
        user.update!(password_automatically_set: true)
      end

      it { is_expected.to eq(:uses_external_authenticator) }
    end

    context 'when group enforces 2FA', :sidekiq_inline do
      let(:group_require_two_factor_authentication) { true }

      it { is_expected.to eq(:group_2fa_enforcement) }
    end

    context 'when instance enforces 2FA' do
      before do
        stub_application_setting(require_two_factor_authentication: true)
      end

      it { is_expected.to eq(:instance_2fa_enforcement) }
    end

    context 'when email OTP enforcement is in the future' do
      let(:email_otp_required_after) { 1.day.from_now }

      it { is_expected.to eq(:future_enforcement) }
    end

    context 'when instance enforces email OTP as a minimum' do
      before do
        stub_application_setting(require_minimum_email_based_otp_for_users_with_passwords: true)
      end

      it { is_expected.to eq(:two_factor_required) }

      context 'when user has 2FA' do
        before do
          allow(user).to receive(:two_factor_enabled?).and_return(true)
        end

        it { is_expected.to be_nil }
      end
    end
  end

  describe '#set_email_otp_required_after_based_on_restrictions' do
    # otp_required_for_login maps to the use of App-based TOTP or
    # WebAuthN
    let(:new_otp_required_for_login) { false }
    let(:new_email_otp_required_after) { email_otp_required_after }

    before do
      user.otp_required_for_login = new_otp_required_for_login
      user.email_otp_required_after = new_email_otp_required_after
    end

    subject(:setter) do
      user.set_email_otp_required_after_based_on_restrictions
    end

    it 'is a no-op when otp_required_for_login and email_otp_required_after have not changed' do
      expect { setter }.not_to change { user }
    end

    context 'when user enrolls in 2FA' do
      let(:new_otp_required_for_login) { true }

      context 'when FF is disabled' do
        before do
          stub_feature_flags(email_based_mfa: false)
        end

        it 'user remains enrolled in email MFA' do
          expect { setter }.not_to change { user }
          expect(user.email_otp_required_after.past?).to be true
        end
      end

      context 'when user enables 2FA without mandatory policy' do
        it 'user remains enrolled in email MFA' do
          expect { setter }.not_to change { user }
          expect(user.email_otp_required_after.past?).to be true
        end
      end

      context 'when user enables 2FA with mandatory group policy', :sidekiq_inline do
        let(:group_require_two_factor_authentication) { true }

        it 'disables enrollment in email-based OTP' do
          expect { setter }.to change { user.email_otp_required_after }.to nil
        end
      end

      context 'when user enables 2FA with mandatory instance policy' do
        before do
          stub_application_setting(require_two_factor_authentication: true)
          allow(user).to receive(:two_factor_enabled?).and_return(true)
        end

        it 'disables enrollment in email-based OTP' do
          expect { setter }.to change { user.email_otp_required_after }.to nil
        end
      end
    end

    context 'when user is enrolled in 2FA and disables it', :freeze_time do
      let(:email_otp_required_after) { nil }
      let(:user) { create(:user, :two_factor, email_otp_required_after: email_otp_required_after) }

      it 'allows user to remain opted out of email-based OTP' do
        expect { setter }.not_to change { user.email_otp_required_after }
      end

      context 'when email OTP is required as a minimum' do
        before do
          stub_application_setting(require_minimum_email_based_otp_for_users_with_passwords: true)
        end

        it 'enrolls them in email-based OTP' do
          expect { setter }.to change { user.email_otp_required_after }.to Time.current
        end
      end
    end

    context 'when user self enrols in email-based OTP', :freeze_time do
      let(:email_otp_required_after) { nil }
      let(:new_email_otp_required_after) { Time.current }

      it 'does not change their enrolment' do
        expect { setter }.not_to change { user.email_otp_required_after }
        user.save!
        user.reload
        expect(user.email_otp_required_after).to eq(new_email_otp_required_after)
      end
    end

    context 'when user self un-enrols in email-based OTP' do
      let(:new_email_otp_required_after) { nil }

      it 'does not change their un-enrolment' do
        expect { setter }.not_to change { user.email_otp_required_after }
      end

      context 'when email OTP is required as a minimum' do
        before do
          stub_application_setting(require_minimum_email_based_otp_for_users_with_passwords: true)
        end

        it 'does not allow it to be changed and keeps them enrolled in email-based OTP' do
          expect { setter }.to change { user.email_otp_required_after }.to email_otp_required_after
        end
      end
    end

    context 'when user enables 2FA AND email OTP at the same time under mandatory policy', :freeze_time do
      let(:email_otp_required_after) { nil }
      let(:new_otp_required_for_login) { true }
      let(:new_email_otp_required_after) { Time.current }

      before do
        stub_application_setting(require_two_factor_authentication: true)
      end

      it 'disables email OTP due to mandatory policy taking precedence' do
        expect { setter }.to change { user.email_otp_required_after }.to nil
      end
    end

    it 'does not persist changes to database' do
      expect { setter }.not_to change { user.reload.email_otp_required_after }
    end
  end

  describe '#validate_email_otp_required_after' do
    before do
      allow(user).to receive(:has_mandatory_two_factor_policy?).and_call_original
      allow(user).to receive(:must_require_email_otp?).and_call_original
      allow(user).to receive(:two_factor_enabled?).and_call_original
    end

    subject(:validation) { user.validate_email_otp_required_after }

    context 'when neither otp_required_for_login nor email_otp_required_after have changed' do
      it 'returns early without validating' do
        validation
        expect(user).not_to have_received(:two_factor_enabled?)
      end
    end

    context 'when FF is disabled' do
      before do
        stub_feature_flags(email_based_mfa: false)
      end

      it 'returns early without validating' do
        user.otp_required_for_login = true
        validation
        expect(user).not_to have_received(:two_factor_enabled?)
      end
    end

    context 'with no restrictions' do
      it 'allows enabling 2FA with Email OTP off' do
        user.otp_required_for_login = true
        validation
        expect(user.errors[:email_otp_required_after]).to be_empty
      end

      it 'allows enabling both 2FA and Email OTP' do
        user.otp_required_for_login = true
        user.email_otp_required_after = Time.current

        validation
        expect(user.errors[:email_otp_required_after]).to be_empty
      end

      it 'allows enabling Email OTP without 2FA' do
        user.email_otp_required_after = Time.current

        validation
        expect(user.errors[:email_otp_required_after]).to be_empty
      end

      context 'with 2FA already enabled' do
        before do
          user.update!(otp_required_for_login: true)
        end

        it 'allows disabling 2FA with Email OTP off' do
          user.otp_required_for_login = false
          user.email_otp_required_after = nil

          validation
          expect(user.errors[:email_otp_required_after]).to be_empty
        end

        it 'allows disabling 2FA with Email OTP on' do
          user.otp_required_for_login = false
          user.email_otp_required_after = Time.current

          validation
          expect(user.errors[:email_otp_required_after]).to be_empty
        end
      end
    end

    context 'with mandatory 2FA policy' do
      before do
        allow(user).to receive(:has_mandatory_two_factor_policy?).and_return(true)
      end

      it 'allows enabling 2FA with Email OTP off' do
        user.otp_required_for_login = true
        user.email_otp_required_after = nil

        validation
        expect(user.errors[:email_otp_required_after]).to be_empty
      end

      it 'prevents Email OTP remaining enabled when 2FA is turned on' do
        user.otp_required_for_login = true
        user.email_otp_required_after = Time.current

        validation
        expect(user.errors[:email_otp_required_after])
          .to include('is not permitted when 2FA is enforced by a policy')
      end

      context 'with 2FA already enabled' do
        let(:email_otp_required_after) { nil }

        before do
          user.update!(otp_required_for_login: true)
        end

        it 'prevents enabling Email OTP' do
          user.email_otp_required_after = Time.current

          validation
          expect(user.errors[:email_otp_required_after])
            .to include('is not permitted when 2FA is enforced by a policy')
        end
      end
    end

    context 'with minimum Email OTP requirement' do
      before do
        allow(user).to receive(:must_require_email_otp?).and_return(true)
      end

      it 'allows 2FA on with Email OTP on' do
        user.otp_required_for_login = true
        user.email_otp_required_after = Time.current

        validation
        expect(user.errors[:email_otp_required_after]).to be_empty
      end

      it 'allows 2FA on with Email OTP off' do
        user.otp_required_for_login = true
        user.email_otp_required_after = nil

        validation
        expect(user.errors[:email_otp_required_after]).to be_empty
      end

      it 'prevents disabling Email OTP without 2FA' do
        user.email_otp_required_after = nil

        validation
        expect(user.errors[:email_otp_required_after])
          .to include('is required when 2FA disabled')
      end

      context 'with 2FA already enabled' do
        before do
          user.update!(otp_required_for_login: true)
        end

        it 'allows 2FA off with Email OTP on' do
          user.otp_required_for_login = false
          user.email_otp_required_after = Time.current

          validation
          expect(user.errors[:email_otp_required_after]).to be_empty
        end

        it 'prevents 2FA off with Email OTP off' do
          user.otp_required_for_login = false
          user.email_otp_required_after = nil

          validation
          expect(user.errors[:email_otp_required_after])
            .to include('is required when 2FA disabled')
        end
      end
    end
  end

  describe '#has_mandatory_two_factor_policy?' do
    subject { user.send(:has_mandatory_two_factor_policy?) }

    it { is_expected.to be false }

    context 'when instance requires 2FA' do
      before do
        stub_application_setting(require_two_factor_authentication: true)
      end

      it { is_expected.to be true }
    end

    context 'when group requires 2FA', :sidekiq_inline do
      before do
        group.update!(require_two_factor_authentication: true)
        user.reload
      end

      it { is_expected.to be true }
    end

    context 'when both instance and group require 2FA', :sidekiq_inline do
      before do
        stub_application_setting(require_two_factor_authentication: true)
        group.update!(require_two_factor_authentication: true)
      end

      it { is_expected.to be true }
    end
  end
end
