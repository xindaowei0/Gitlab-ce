# frozen_string_literal: true
module API
  class NpmInstancePackages < ::API::Base
    include Gitlab::Utils::StrongMemoize

    helpers ::API::Helpers::Packages::Npm

    feature_category :package_registry
    urgency :low

    helpers do
      def endpoint_scope
        :instance
      end

      def group_or_namespace
        top_namespace_from(params[:package_name])
      end

      def finder_for_endpoint_scope(package_name)
        ::Packages::Npm::PackageFinder.new(package_name, namespace: top_namespace_from(package_name))
      end

      # rubocop:disable Gitlab/StrongMemoizeAttr -- helper method
      def project_id_or_nil
        strong_memoize(:project_id_or_nil) do
          package_name = params[:package_name]

          namespace =
            if Feature.enabled?(:npm_allow_packages_in_multiple_projects, top_namespace_from(package_name))
              top_namespace_from(package_name)
            else
              namespace_path = ::Packages::Npm.scope_of(package_name)
              next unless namespace_path

              Namespace.top_most.by_path(namespace_path)
            end

          next unless namespace

          finder = ::Packages::Npm::PackageFinder.new(
            package_name,
            namespace: namespace
          )

          finder.last&.project_id
        end
      end
      # rubocop:enable Gitlab/StrongMemoizeAttr
    end

    namespace 'packages/npm' do
      include ::API::Concerns::Packages::NpmEndpoints
      include ::API::Concerns::Packages::NpmNamespaceEndpoints
    end
  end
end
