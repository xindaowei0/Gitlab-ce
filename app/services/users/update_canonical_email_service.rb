# frozen_string_literal: true

module Users
  class UpdateCanonicalEmailService
    extend ActiveSupport::Concern

    def initialize(user:)
      raise ArgumentError, "Please provide a user" unless user.is_a?(User)

      @user = user
    end

    def execute
      return unless user.email
      return unless user.email.match? Devise.email_regexp

      canonical_email = ::Gitlab::Utils::Email.normalize_email(user.email)

      return unless canonical_email

      if user.user_canonical_email
        # update to the new value
        user.user_canonical_email.canonical_email = canonical_email
      else
        user.build_user_canonical_email(canonical_email: canonical_email)
      end
    end

    private

    attr_reader :user
  end
end
