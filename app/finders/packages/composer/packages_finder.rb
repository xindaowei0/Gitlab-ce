# frozen_string_literal: true
module Packages
  module Composer
    class PackagesFinder < Packages::GroupPackagesFinder
      extend ::Gitlab::Utils::Override

      def initialize(current_user, group, params = { with_package_registry_enabled: true })
        super(current_user, group, params)
      end

      def execute
        packages_for_group_projects(installable_only: true).preload_composer
      end

      private

      override :base_class
      def base_class
        ::Packages::Composer::Package
      end
    end
  end
end
