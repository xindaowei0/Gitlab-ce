# frozen_string_literal: true

module PersonalAccessTokens
  class LastUsedService
    INTERVAL = 10.minutes

    def initialize(personal_access_token)
      @personal_access_token = personal_access_token
    end

    def execute
      # Needed to avoid calling service on Oauth tokens
      return unless @personal_access_token.has_attribute?(:last_used_at)

      # We _only_ want to update last_used_at and not also updated_at (which
      # would be updated when using #touch).
      return unless update?

      ::Gitlab::Database::LoadBalancing::Session.without_sticky_writes { record_last_used_at }
    end

    private

    def record_last_used_at
      return false unless update?

      obtained = Gitlab::ExclusiveLease
                   .new("personal_access_tokens/last_used_at/#{@personal_access_token.id}", timeout: INTERVAL.to_i)
                   .try_obtain

      @personal_access_token.update_column(:last_used_at, Time.zone.now) if obtained
    end

    def update?
      return false if ::Gitlab::Database.read_only?

      last_used_at = @personal_access_token.last_used_at

      last_used_at.nil? || last_used_at.before?(INTERVAL.ago)
    end
  end
end
