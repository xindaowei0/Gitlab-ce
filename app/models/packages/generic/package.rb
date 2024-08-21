# frozen_string_literal: true

module Packages
  module Generic
    class Package < Packages::Package
      self.allow_legacy_sti_class = true

      after_create_commit :publish_creation_event

      validates :name, format: { with: Gitlab::Regex.generic_package_name_regex }
      validates :version, presence: true, format: { with: Gitlab::Regex.generic_package_version_regex }

      def publish_creation_event
        ::Gitlab::EventStore.publish(
          ::Packages::PackageCreatedEvent.new(data: {
            project_id: project_id,
            id: id,
            name: name,
            version: version,
            package_type: package_type
          })
        )
      end
    end
  end
end
