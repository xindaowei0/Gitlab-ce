# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::Identity, feature_category: :system_access do
  let_it_be(:user) { create(:user) }
  let_it_be(:delegating_user) { create(:user) }

  describe '#composite?' do
    context 'when initialized with a user' do
      subject { described_class.new(user).composite? }

      context 'when delegating user is present' do
        before do
          allow(::Gitlab::Auth::CompositeIdentityEnforcer).to receive(:delegating_user).and_return(delegating_user)
        end

        it { is_expected.to be_truthy }
      end

      context 'when delegating user is not present' do
        it { is_expected.to be_falsey }
      end
    end

    context 'when initialized with something not a user' do
      subject { described_class.new('not a user object').composite? }

      it { is_expected.to be_falsey }
    end
  end

  describe '#delegating_user' do
    subject(:delegating_user) { described_class.new(user).delegating_user }

    it 'calls composite identity enforcer' do
      expect(::Gitlab::Auth::CompositeIdentityEnforcer).to receive(:delegating_user)

      delegating_user
    end
  end
end
