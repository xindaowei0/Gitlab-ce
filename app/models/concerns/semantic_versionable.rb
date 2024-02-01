# frozen_string_literal: true

module SemanticVersionable
  extend ActiveSupport::Concern

  included do
    validate :semver_validation

    after_validation :parse_semver

    # sets the default value for require_semantic_version to true
    self.require_semantic_version = true

    def parse_semver
      parsed = Packages::SemVer.parse(version_column_data)

      return if parsed.nil?

      self.major = parsed.major
      self.minor = parsed.minor
      self.patch = parsed.patch
      self.prerelease = parsed.prerelease
    end

    private

    def version_column_data
      send(self.class.semantic_versionable_column_name) # rubocop:disable GitlabSecurity/PublicSend -- not user provided input
    end

    def semver_validation
      return unless self.class.require_semantic_version
      return if Gitlab::Regex.semver_regex.match?(version_column_data)

      errors.add(self.class.semantic_versionable_column_name,
        _("must be in semver format"))
    end
  end

  class_methods do
    attr_accessor :semantic_versionable_column_name, :require_semantic_version

    def semantic_versionable_column(column_name)
      self.semantic_versionable_column_name = column_name
    end

    def semantic_version_required(value)
      self.require_semantic_version = value
    end
  end
end
