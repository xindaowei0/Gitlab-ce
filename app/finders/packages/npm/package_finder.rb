# frozen_string_literal: true

module Packages
  module Npm
    class PackageFinder
      delegate :last, to: :execute

      def initialize(params, project: nil, namespace: nil)
        @params = params
        @project = project
        @namespace = namespace
      end

      def execute
        packages = base.npm.installable
        packages = by_name(packages)
        by_version(packages)
      end

      private

      attr_reader :params, :project, :namespace

      def base
        if project
          packages_for_project
        elsif namespace
          packages_for_namespace
        else
          ::Packages::Package.none
        end
      end

      def packages_for_project
        project.packages
      end

      def packages_for_namespace
        ::Packages::Package.for_projects(namespace.all_projects)
      end

      def by_name(packages)
        return packages unless params[:name].present?

        packages.with_name(params[:name])
      end

      def by_version(packages)
        return packages unless params[:version].present?

        packages.with_version(params[:version])
      end
    end
  end
end
