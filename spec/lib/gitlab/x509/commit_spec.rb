# frozen_string_literal: true
require 'spec_helper'

# This class inherits from Gitlab::Repositories::BaseSignedCommit
RSpec.describe Gitlab::X509::Commit, feature_category: :source_code_management do
  let(:commit_sha) { '189a6c924013fc3fe40d6f1ec1dc20214183bc97' }
  let_it_be(:user) { create(:user, email: X509Helpers::User1.certificate_email) }
  let_it_be(:project) { create(:project, :repository, path: X509Helpers::User1.path, creator: user) }
  let(:commit) { project.commit_by(oid: commit_sha) }
  let(:x509_commit) { described_class.new(commit) }
  # A new instance is required so that @signature will be empty,
  # but that the lazy_signature exists in the database
  # You have to instantiate x509_commit before x509_with_cached_signature
  let(:x509_commit_with_cached_signature) { described_class.new(commit) }
  let(:signature) { x509_commit.signature }
  let(:store) { OpenSSL::X509::Store.new }
  let(:certificate) { OpenSSL::X509::Certificate.new(X509Helpers::User1.trust_cert) }

  before do
    store.add_cert(certificate) if certificate
    allow(OpenSSL::X509::Store).to receive(:new).and_return(store)
  end

  describe "attributes" do
    it 'x509 commit signature contains committer email' do
      expect(signature.committer_email).to eq("r.meier@siemens.com")
    end

    context 'when check_for_mailmapped_commit_emails feature flag is disabled' do
      before do
        stub_feature_flags(check_for_mailmapped_commit_emails: false)
      end

      it 'x509 commit signature does not contain an committer email' do
        expect(signature.committer_email).to be_nil
      end
    end
  end

  context 'when signature committer_email is nil' do
    before do
      signature
    end

    it 'updates committer_email with signature_data committer_email' do
      stored_signature = CommitSignatures::X509CommitSignature.find_by_commit_sha(commit_sha)
      stored_signature.update!(committer_email: nil)

      expect { described_class.new(commit).update_signature!(stored_signature) }.to(
        change { signature.reload.committer_email }.from(nil).to('r.meier@siemens.com')
      )
    end

    context 'when check_for_mailmapped_commit_emails feature flag is disabled' do
      before do
        stub_feature_flags(check_for_mailmapped_commit_emails: false)
      end

      it 'does not update committer_email with signature_data committer_email' do
        stored_signature = CommitSignatures::X509CommitSignature.find_by_commit_sha(commit_sha)
        stored_signature.update!(committer_email: nil)

        expect { described_class.new(commit).update_signature!(stored_signature) }.not_to change {
          stored_signature.reload.committer_email
        }
      end
    end
  end

  describe '#signature' do
    context 'returns the cached signature' do
      it 'on second call' do
        allow_any_instance_of(described_class).to receive(:new).and_call_original
        expect_any_instance_of(described_class).to receive(:create_cached_signature!).and_call_original

        signature

        # consecutive call
        expect(described_class).not_to receive(:create_cached_signature!).and_call_original
        signature
      end
    end

    context 'unsigned commit' do
      let(:project) { create :project, :repository, path: X509Helpers::User1.path }
      let(:commit_sha) { X509Helpers::User1.commit }
      let(:commit) { create :commit, project: project, sha: commit_sha }

      it 'returns nil' do
        expect(signature).to be_nil
      end
    end

    describe 'updating the cached signature' do
      context "when cached_signature is nil" do
        it "does not update the cached signature" do
          BatchLoader::Executor.clear_current

          expect(x509_commit_with_cached_signature)
            .not_to receive(:update_signature!)

          x509_commit_with_cached_signature.signature
        end
      end

      context "when committer email is not missing" do
        before do
          signature.update!(committer_email: "test@example.com")
        end

        it "does not update the cached signature" do
          BatchLoader::Executor.clear_current

          expect(x509_commit_with_cached_signature)
            .not_to receive(:update_signature!)

          x509_commit_with_cached_signature.signature
        end
      end

      context "when check_for_mailmapped_commit_emails is disabled" do
        before do
          stub_feature_flags(check_for_mailmapped_commit_emails: false)
        end

        it "does not update the cached signature" do
          BatchLoader::Executor.clear_current

          expect(x509_commit_with_cached_signature)
            .not_to receive(:update_signature!)

          x509_commit_with_cached_signature.signature
        end
      end

      context "when cached_signature exists, and committer email is missing" do
        let(:certificate) { nil }
        let(:signature_data) do
          {
            signature: GpgHelpers::User1.signed_commit_signature,
            signed_text: GpgHelpers::User1.signed_commit_base_data,
            signer: signer,
            author_email: user_email
          }
        end

        before do
          # Instantiating this one will but the commit signature in the database.
          # This way we can make sure the cached_signature exists to test the logic flow.
          x509_commit.signature

          cert = OpenSSL::X509::Certificate.new(X509Helpers::User1.trust_cert)

          store.add_cert(cert)

          stored_signature = CommitSignatures::X509CommitSignature.find_by_commit_sha(commit_sha)

          # This will get set to `@signature_data` in the class
          allow(Gitlab::Git::Commit).to receive(:extract_signature_lazily)
            .with(Gitlab::Git::Repository, commit_sha)
            .and_return(stored_signature.attributes.symbolize_keys)

          # Do this so `committer_email_missing`? can return true
          stored_signature.update!(committer_email: nil)
        end

        it 'updates the cached signature' do
          BatchLoader::Executor.clear_current

          expect(x509_commit_with_cached_signature)
            .to receive(:update_signature!)
            .with(signature)
            .and_call_original

          x509_commit_with_cached_signature.signature
        end
      end
    end
  end

  describe '#update_signature!' do
    let(:certificate) { nil }

    it 'updates verification status' do
      signature

      cert = OpenSSL::X509::Certificate.new(X509Helpers::User1.trust_cert)
      store.add_cert(cert)

      stored_signature = CommitSignatures::X509CommitSignature.find_by_commit_sha(commit_sha)
      expect { described_class.new(commit).update_signature!(stored_signature) }.to(
        change { signature.reload.verification_status }.from('unverified').to('verified')
      )
    end
  end
end
