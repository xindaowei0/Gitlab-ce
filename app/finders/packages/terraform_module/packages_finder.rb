# frozen_string_literal: true

module Packages
  module TerraformModule
    class PackagesFinder
      def initialize(project, params = {})
        @project = project
        @params = params
      end

      def execute
        return ::Packages::Package.none unless project && params[:package_name]

        packages
      end

      private

      attr_reader :project, :params

      def packages
        result = base
          .with_name(params[:package_name])
          .installable

        params[:package_version] ? result.with_version(params[:package_version]) : result.has_version.order_version_desc
      end

      def base
        if Feature.enabled?(:terraform_extract_terraform_package_model, Feature.current_request)
          ::Packages::TerraformModule::Package.for_projects(project)
        else
          project.packages.terraform_module
        end
      end
    end
  end
end
