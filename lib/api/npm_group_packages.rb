# frozen_string_literal: true

module API
  class NpmGroupPackages < ::API::Base
    include Gitlab::Utils::StrongMemoize

    helpers ::API::Helpers::Packages::Npm

    feature_category :package_registry
    urgency :low

    helpers do
      def endpoint_scope
        :group
      end

      def group_or_namespace
        group
      end

      def finder_for_endpoint_scope(package_name)
        ::Packages::Npm::PackageFinder.new(package_name, namespace: group)
      end

      # rubocop:disable Gitlab/StrongMemoizeAttr -- helper method
      def project_id_or_nil
        strong_memoize(:project_id_or_nil) do
          finder = ::Packages::Npm::PackageFinder.new(
            params[:package_name],
            namespace: group
          )

          finder.last&.project_id
        end
      end
      # rubocop:enable Gitlab/StrongMemoizeAttr
    end

    params do
      requires :id, types: [String, Integer], desc: 'The ID or URL-encoded path of the group'
    end
    resource :groups, requirements: API::NAMESPACE_OR_PROJECT_REQUIREMENTS do
      namespace ':id/-/packages/npm' do
        include ::API::Concerns::Packages::NpmEndpoints
        include ::API::Concerns::Packages::NpmNamespaceEndpoints
      end
    end
  end
end
