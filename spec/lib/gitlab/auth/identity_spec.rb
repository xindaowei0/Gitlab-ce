# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Auth::Identity, :request_store, feature_category: :system_access do
  let_it_be(:primary_user) { create(:user) }
  let_it_be(:scoped_user) { create(:user) }

  describe '.store_from_oauth_token' do
    let_it_be(:token_scopes) { [:api, :"user:#{scoped_user.id}"] }
    let_it_be(:oauth_access_token) { create(:oauth_access_token, user: primary_user, scopes: token_scopes) }

    subject(:identity) { described_class.store_from_oauth_token(oauth_access_token) }

    context 'when composite identity is required for the actor' do
      before do
        allow(primary_user).to receive(:has_composite_identity?).and_return(true)
      end

      it 'returns an identity' do
        expect(identity).to be_composite
        expect(identity).to be_linked
        expect(identity).to be_valid

        expect(identity.scoped_user).to eq(scoped_user)
      end

      context 'when oauth token does not have required scopes' do
        let(:oauth_access_token) { create(:oauth_access_token, user: primary_user, scopes: [:api]) }

        it 'fabricates a composite identity which is not valid' do
          expect(identity).to be_composite
          expect(identity).not_to be_linked
          expect(identity).not_to be_valid
        end
      end

      context 'when an identity was already stored for a different composite user' do
        let_it_be(:different_user) { create(:user) }
        let_it_be(:new_token_scopes) { [:api, :"user:#{different_user.id}"] }
        let_it_be(:new_oauth_access_token) do
          create(:oauth_access_token, user: primary_user, scopes: new_token_scopes)
        end

        it 'raises an error' do
          expect(identity).to be_valid

          expect { described_class.store_from_oauth_token(new_oauth_access_token) }
            .to raise_error(::Gitlab::Auth::Identity::TooManyIdentitiesLinkedError)
        end
      end

      context 'when actor user does not have composite identity enforced' do
        before do
          allow(primary_user).to receive(:has_composite_identity?).and_return(false)
        end

        context 'when token has composite user scope' do
          it 'returns an identity' do
            expect(identity).not_to be_composite
            expect(identity).not_to be_linked
          end
        end

        context 'when token does not have composite user scope' do
          let_it_be(:token_scopes) { [:api] }
          let_it_be(:oauth_access_token) do
            create(:oauth_access_token, user: primary_user, scopes: token_scopes)
          end

          it 'returns an identity' do
            expect(identity).not_to be_composite
            expect(identity).not_to be_linked
          end
        end
      end
    end

    context 'when composite identity is not required for the actor' do
      it 'fabricates a valid identity' do
        expect(identity).not_to be_composite
        expect(identity).to be_valid
      end
    end
  end

  describe '.with_composite_identity' do
    let_it_be(:nested_primary_user) { create(:user) }
    let_it_be(:nested_scoped_user) { create(:user) }

    before do
      allow(primary_user).to receive(:has_composite_identity?).and_return(true)
      allow(nested_primary_user).to receive(:has_composite_identity?).and_return(true)
    end

    def expect_identity(primary_user, scoped_user)
      identity = described_class.current_identity

      expect(identity).to be_linked
      expect(identity.primary_user).to eq(primary_user)
      expect(identity.scoped_user).to eq(scoped_user)
    end

    context 'when identity exists before the block' do
      before do
        described_class.new(primary_user: primary_user, scoped_user: scoped_user).store!
      end

      it 'temporarily changes the scope of the composite identity' do
        expect_identity(primary_user, scoped_user)

        described_class.with_composite_identity(primary_user: nested_primary_user, scoped_user: nested_scoped_user) do
          expect_identity(nested_primary_user, nested_scoped_user)
        end

        expect_identity(primary_user, scoped_user)
      end
    end

    context 'when no linked identity exist before the block' do
      it 'sets a new temporary scope of the composite identity' do
        expect(described_class.current_identity).to be_nil

        described_class.with_composite_identity(primary_user: nested_primary_user, scoped_user: nested_scoped_user) do
          expect_identity(nested_primary_user, nested_scoped_user)
        end

        expect(described_class.current_identity).to be_nil
      end
    end
  end

  describe '.restore_from_sidekiq_job' do
    context 'when job has primary and scoped identity stored' do
      let(:job) { { 'jid' => 123, 'sqci' => [primary_user.id, scoped_user.id] } }

      before do
        allow(User).to receive(:find).with(primary_user.id).and_return(primary_user)
        allow(User).to receive(:find).with(scoped_user.id).and_return(scoped_user)

        allow(primary_user).to receive(:has_composite_identity?).and_return(true)
      end

      it 'finds and links primary user with scoped user' do
        identity = described_class.restore_from_sidekiq_job(job)

        expect(identity).to be_linked
        expect(identity.primary_user).to eq(primary_user)
        expect(identity.scoped_user).to eq(scoped_user)
      end
    end

    context 'when linked identity in job is an unexpected value' do
      let(:job) { { 'jid' => 123, 'sqci' => [primary_user.id] } }

      it 'finds and links primary user with scoped user' do
        expect { described_class.restore_from_sidekiq_job(job) }
          .to raise_error(described_class::IdentityError)
      end
    end
  end

  describe '#store_in_job' do
    let(:job) { { 'jid' => 123 } }

    subject(:identity) { described_class.new(primary_user: primary_user, scoped_user: scoped_user) }

    it 'sets a job attribute' do
      identity.store_in_job(job)

      expect(job[described_class::SIDEKIQ_JOB_ARG])
        .to eq([primary_user.id, scoped_user.id])
    end
  end
end
