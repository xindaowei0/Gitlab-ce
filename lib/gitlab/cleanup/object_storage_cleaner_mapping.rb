# frozen_string_literal: true

module Gitlab
  module Cleanup
    module ObjectStorageCleanerMapping
      # Maps storage locations to their respective model classes and cleaners
      MAPPING = {
        artifacts: {
          model_class: 'Ci::JobArtifact',
          cleaner_class: 'Gitlab::Cleanup::RemoteArtifacts',
          table_name: 'ci_job_artifacts'
        },
        ci_secure_files: {
          model_class: 'Ci::SecureFile',
          cleaner_class: 'Gitlab::Cleanup::RemoteCiSecureFiles',
          table_name: 'ci_secure_files'
        },
        external_diffs: {
          model_class: 'MergeRequestDiff',
          cleaner_class: 'Gitlab::Cleanup::RemoteMergeRequestDiffs',
          table_name: 'merge_request_diffs'
        },
        lfs: {
          model_class: 'LfsObject',
          cleaner_class: 'Gitlab::Cleanup::RemoteLfsObjects',
          table_name: 'lfs_objects'
        },
        packages: {
          model_class: 'Packages::PackageFile',
          cleaner_class: 'Gitlab::Cleanup::RemotePackageFiles',
          table_name: 'packages_package_files'
        },
        pages: {
          model_class: 'PagesDeployment',
          cleaner_class: 'Gitlab::Cleanup::RemotePagesDeployments',
          table_name: 'pages_deployments'
        },
        terraform_state: {
          model_class: 'Terraform::StateVersion',
          cleaner_class: 'Gitlab::Cleanup::RemoteTerraformStateVersions',
          table_name: 'terraform_state_versions'
        },
        uploads: {
          model_class: 'Upload',
          cleaner_class: 'Gitlab::Cleanup::RemoteUploads',
          table_name: 'uploads'
        }
      }.freeze

      def self.buckets
        MAPPING.keys
      end

      def self.get_config_for_type(bucket)
        MAPPING[bucket]
      end

      def self.model_class_for(bucket)
        config = get_config_for_type(bucket)
        config[:model_class].constantize
      end

      def self.cleaner_class_for(bucket)
        config = get_config_for_type(bucket)
        config[:cleaner_class].constantize
      end

      def self.table_name_for(bucket)
        config = get_config_for_type(bucket)
        config[:table_name]
      end
    end
  end
end
