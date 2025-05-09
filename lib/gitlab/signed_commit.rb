# frozen_string_literal: true

module Gitlab
  class SignedCommit
    include Gitlab::Utils::StrongMemoize

    delegate :id, to: :@commit

    def initialize(commit)
      @commit = commit

      if commit.project
        repo = commit.project.repository.raw_repository
        @signature_data = Gitlab::Git::Commit.extract_signature_lazily(repo, commit.sha || commit.id)
      end

      lazy_signature
    end

    def signature
      return @signature if @signature

      cached_signature = lazy_signature&.itself

      # We need to update the cache if there is no author_email for a verified system commit.
      # For such commits, GitLab signs the commit directly, and since GitLab is not a user,
      # user_id can be nil. Therefore, we use author_email for verification instead of user_id.
      if cached_signature.present? && verified_system_author_email_missing?(cached_signature) && Feature.enabled?(
        :check_for_mailmapped_commit_emails, @commit.project)
        return @signature = update_author_email!(cached_signature)
      end

      return @signature = cached_signature if cached_signature.present?

      @signature = create_cached_signature!
    end

    def verified_system_author_email_missing?(cached_signature)
      ui_or_x509?(cached_signature) && cached_signature.author_email.nil? && author_email.present?
    end

    def ui_or_x509?(cached_signature)
      cached_signature.verified_system? || cached_signature.x509?
    end

    def update_signature!(cached_signature)
      cached_signature.update!(attributes)
      @signature = cached_signature
    end

    def update_author_email!(cached_signature)
      return cached_signature if cached_signature.author_email

      cached_signature.update!(author_email: author_email)
      @signature = cached_signature
    end

    def signature_text
      strong_memoize(:signature_text) do
        @signature_data.itself ? @signature_data[:signature] : nil
      end
    end

    def signed_text
      strong_memoize(:signed_text) do
        @signature_data.itself ? @signature_data[:signed_text] : nil
      end
    end

    def signer
      strong_memoize(:signer) do
        @signature_data.itself ? @signature_data[:signer] : nil
      end
    end

    def author_email
      strong_memoize(:author_email) do
        @signature_data.itself ? @signature_data[:author_email] : nil
      end
    end

    private

    def signature_class
      raise NotImplementedError, '`signature_class` must be implmented by subclass`'
    end

    def lazy_signature
      BatchLoader.for(@commit.sha).batch do |shas, loader|
        signature_class.by_commit_sha(shas).each do |signature|
          loader.call(signature.commit_sha, signature)
        end
      end
    end

    def create_cached_signature!
      return if attributes.nil?

      return signature_class.new(attributes) if Gitlab::Database.read_only?

      signature_class.safe_create!(attributes)
    end
  end
end
