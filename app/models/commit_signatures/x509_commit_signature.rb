# frozen_string_literal: true

module CommitSignatures
  class X509CommitSignature < ApplicationRecord
    include CommitSignature
    include SignatureType

    belongs_to :x509_certificate, class_name: 'X509Certificate', foreign_key: 'x509_certificate_id', optional: false

    validates :x509_certificate_id, presence: true

    def type
      :x509
    end

    def x509_commit
      return unless commit

      Gitlab::X509::Commit.new(commit)
    end

    def signed_by_user
      commit&.committer
    end

    def emails_for_verification
      return verified_committer_emails if verified_system?

      return verified_committer_emails & x509_certificate.all_emails if x509?

      signed_by_user&.verified_emails
    end

    def verified_committer_emails
      user = User.find_by_any_email(committer_email, confirmed: true)
      return user.verified_emails if user

      []
    end
  end
end
