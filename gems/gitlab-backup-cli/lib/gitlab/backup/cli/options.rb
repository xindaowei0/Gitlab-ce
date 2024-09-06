# frozen_string_literal: true

module Gitlab
  module Backup
    module Cli
      # Backup options provided by the command line interface
      class Options
        # Backup ID is the backup filename portion without extensions
        # When this option is not provided, the backup name will be based on date, timestamp and gitlab version
        #
        # @return [String|Nil] backup id that is used as part of filename
        attr_accessor :backup_id

        # A custom directory to send your remote backups to
        # It can be used to group different types of backups (ex: daily, weekly)
        #
        # @return [String|Nil]
        attr_accessor :remote_directory

        # If the container registry is using object storage, this is the bucket that is used
        #
        # @return [String|Nil]
        attr_accessor :container_registry_bucket

        # If we are backing up object storage in GCP, this is a file containing the service account credentials to use
        attr_accessor :service_account_file

        # What strategy the backup process should use
        #
        # @return [Strategy::STREAM|Strategy::COPY]
        attr_accessor :strategy

        ####### The following are only used for Database target #######

        # Run incremental backup?
        #
        # @return [Boolean] whether to run an incremental backup
        attr_accessor :incremental
        alias_method :incremental?, :incremental

        # Whether to bypass warnings when performing dangerous operations
        # This is currently being used for the database restore task only
        #
        # @return [Boolean] whether to bypass warnings and perform dangerous operations
        attr_accessor :force
        alias_method :force?, :force

        ####### End of Database target options #######

        ####### The following are only used for Repositories target #######

        # When using multiple repository storages, repositories can be backed up and restored in parallel
        # This option allows to customize the overall limit.
        #
        # This is only used by repository backup and restore steps (GitalyBackup)
        #
        # @return [Integer|Nil] limit of backup or restore operations to happen in parallel overall
        attr_accessor :max_parallelism

        # When using multiple repository storages, repositories can be backed up and restored in parallel
        # This option allows to customize the limit per storage.
        #
        # This is only used by repository backup and restore steps (GitalyBackup)
        #
        # @return [Integer|Nil] limit of backup or restore operations to happen in parallel per storage
        attr_accessor :max_storage_parallelism

        # When using multiple repository storages, repositories from specific storages can be backed up
        # separately by running the backup operation while setting this option
        #
        # @return [Array<String>] a list of repository storages to be backed up
        attr_accessor :repositories_storages

        # In order to backup specific repositories, multiple paths containing the
        # selected namespaces will be used to find which repositories to backup
        #
        # Ex: ['group-a', 'group-b/project-c'] will select all projects in group-a and project-c in group-b
        # This can be combined with #skip_repositories_paths
        #
        # @return [Array<String>] a list of paths to select which repositories to backup
        attr_accessor :repositories_paths

        # In order to backup specific repositories, multiple paths containing the
        # selected namespaces can be specified using #repositories_paths. To further
        # refine the list, a new list of paths can be provided to be skipped among
        # the previous pre-selected ones.
        #
        # Ex: for a repository_paths containing ['group-a'] and skip_repository_paths
        # containing ['group-a/project-d'], all projects in `group-a` except `project-d`
        # will be backed up
        #
        # @return [Array<String>] a list of paths to skip backup
        attr_accessor :skip_repositories_paths

        ####### End of Repositories target options #######

        DEFAULT_OPTIONS = {
          backup_id: nil,
          force: false,
          incremental: false,
          container_registry_bucket: nil,
          max_parallelism: nil,
          max_storage_parallelism: nil,
          remote_directory: nil,
          repository_paths: [],
          repository_storages: [],
          skip_repository_paths: [],
          service_account_file: nil,
          strategy: Strategy::STREAM
        }.freeze

        def initialize(option_values: {})
          option_values = DEFAULT_OPTIONS.merge(option_values)

          @backup_id                 = option_values[:backup_id]
          @container_registry_bucket = option_values[:container_registry_bucket]
          @force                     = option_values[:force]
          @incremental               = option_values[:incremental]
          @max_parallelism           = option_values[:max_parallelism]
          @max_storage_parallelism   = option_values[:max_storage_parallelism]
          @remote_directory          = option_values[:remote_directory]
          @repository_paths          = option_values[:repository_paths]
          @repository_storages       = option_values[:repository_storages]
          @skip_repository_paths     = option_values[:skip_repository_paths]
          @service_account_file      = option_values[:service_account_file]
          @strategy                  = option_values[:strategy]
        end
      end
    end
  end
end
