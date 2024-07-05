# frozen_string_literal: true

module Authz
  class PersonalAccessTokenAdvancedScopes < ApplicationRecord
    belongs_to :personal_access_token

    validates :methods, presence: true
    validates :path_regex, presence: true

    validate :validate_methods
    validate :validate_path_regex
    validate :personal_access_token_advanced_scopes_limit, on: :create

    ADVANCED_SCOPES_MAX_LINES = 10

    private

    def validate_path_regex
      Gitlab::UntrustedRegexp.new(path_regex)
    rescue RegexpError => e
      errors.add(:path_regex, "error in \"#{path_regex}\" : #{e.message}")
    end

    def personal_access_token_advanced_scopes_limit
      return unless personal_access_token.personal_access_token_advanced_scopes.count >= ADVANCED_SCOPES_MAX_LINES

      errors.add :advanced_scopes,
        format(_("is too long (%{current_value}). The maximum size is %{max_size}."),
          current_value: personal_access_token.personal_access_token_advanced_scopes.count,
          max_size: ADVANCED_SCOPES_MAX_LINES)
    end

    def validate_methods
      valid_methods = %w[GET POST PUT DELETE PATCH HEAD OPTIONS]
      invalid_methods = methods - valid_methods
      return unless invalid_methods.any?

      errors.add(:methods, "contains invalid methods: #{invalid_methods.join(', ')}")
    end
  end
end
