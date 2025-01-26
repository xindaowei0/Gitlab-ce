# frozen_string_literal: true

module Packages
  module Helm
    class PackagesFinder
      include ::Packages::FinderHelper

      def initialize(project, channel)
        @project = project
        @channel = channel
      end

      def max_packages_count
        ::Gitlab::CurrentSettings.current_application_settings.package_registry&.fetch('helm_max_packages_count', 1000)
      end

      def execute
        return ::Packages::Package.none if @channel.blank? || @project.blank?

        pkg_files = ::Packages::PackageFile.for_helm_with_channel(@project, @channel)

        # we use a subquery to get unique packages and at the same time
        # order + limit them.
        ::Packages::Package
          .limit_recent(max_packages_count)
          .id_in(pkg_files.select(:package_id))
      end
    end
  end
end
