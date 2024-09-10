# frozen_string_literal: true

module Packages
  module Pypi
    class PackagesFinder < ::Packages::GroupOrProjectPackageFinder
      extend ::Gitlab::Utils::Override

      def initialize(current_user, project_or_group, params = {})
        super(current_user, project_or_group, params.merge(packages_class: ::Packages::Pypi::Package))
      end

      def execute
        return packages unless @params[:package_name]

        packages.with_normalized_pypi_name(@params[:package_name])
      end

      private

      def packages
        if Feature.enabled?(:pypi_extract_pypi_package_model, Feature.current_request)
          base.has_version
        else
          base.pypi.has_version
        end
      end

      override :project_packages
      def project_packages
        if Feature.enabled?(:pypi_extract_pypi_package_model, Feature.current_request)
          ::Packages::Pypi::Package.for_projects(@project_or_group).installable
        else
          super
        end
      end

      override :group_packages
      def group_packages
        if Feature.enabled?(:pypi_extract_pypi_package_model, Feature.current_request)
          packages_visible_to_user(
            @current_user,
            within_group: @project_or_group,
            with_package_registry_enabled: true,
            packages_class: ::Packages::Pypi::Package
          )
        else
          packages_visible_to_user(
            @current_user,
            within_group: @project_or_group,
            with_package_registry_enabled: true
          )
        end
      end
    end
  end
end
