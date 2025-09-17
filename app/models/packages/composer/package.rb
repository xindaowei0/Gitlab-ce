# frozen_string_literal: true

module Packages
  module Composer
    class Package < ::Packages::Package
      self.table_name = 'packages_composer_packages'

      validate :valid_composer_global_name
      validates :version, format: { with: Gitlab::Regex.semver_regex, message: Gitlab::Regex.semver_regex_message },
        unless: -> { Gitlab::Regex.composer_dev_version_regex.match(version.to_s) }
      validates :name, format: { with: Gitlab::Regex.package_name_regex }

      scope :with_composer_target, ->(target) { where(target_sha: target) }

      attribute :package_type, :string, default: 'composer'

      self.inheritance_column = nil # rubocop:disable Database/AvoidInheritanceColumn -- supress single table inheritance

      private

      def valid_composer_global_name
        return unless self.class.not_pending_destruction
                                .with_name(name)
                                .where.not(project_id: project_id)
                                .exists?

        errors.add(:name, 'is already taken by another project')
      end
    end
  end
end
