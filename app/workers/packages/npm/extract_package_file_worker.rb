# frozen_string_literal: true

module Packages
  module Npm
    class ExtractPackageFileWorker
      include ApplicationWorker
      include ::Packages::ErrorHandling

      data_consistency :sticky
      queue_namespace :package_repositories
      feature_category :package_registry
      deduplicate :until_executed
      idempotent!

      def perform(user_id, package_file_id, deprecate)
        user = User.find_by_id(user_id)
        return unless user

        package_file = ::Packages::PackageFile.find_by_id(package_file_id)
        return unless package_file

        params = { deprecate: }

        ::Packages::Npm::ExtractPackageFileService.new(package_file:, user:, params:).execute
      rescue StandardError => exception
        process_package_file_error(
          package_file: package_file,
          exception: exception
        )
      end
    end
  end
end
