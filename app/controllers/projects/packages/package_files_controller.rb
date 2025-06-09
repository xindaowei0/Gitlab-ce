# frozen_string_literal: true

module Projects
  module Packages
    class PackageFilesController < ApplicationController
      include PackagesAccess
      include SendFileUpload

      feature_category :package_registry

      def download
        package_file = project.package_files.find(params.permit(:id)[:id])

        package_file.package.touch_last_downloaded_at

        send_upload(package_file.file, attachment: package_file.file_name_for_download, ssrf_params: ssrf_params)
      end

      private

      def ssrf_params
        return {} if Feature.disabled?(:package_registry_ssrf_protection, project)

        {
          ssrf_filter: true,
          allow_localhost: allow_localhost?,
          allowed_uris: ObjectStoreSettings.enabled_endpoint_uris
        }
      end

      def allow_localhost?
        Gitlab.dev_or_test_env? || Gitlab::CurrentSettings.allow_local_requests_from_web_hooks_and_services?
      end
    end
  end
end
