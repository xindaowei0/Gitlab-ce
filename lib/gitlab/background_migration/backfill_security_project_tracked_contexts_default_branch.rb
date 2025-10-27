# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillSecurityProjectTrackedContextsDefaultBranch < BatchedMigrationJob
      operation_name :backfill_security_project_tracked_contexts_default_branch
      feature_category :vulnerability_management

      def perform
        each_sub_batch do |sub_batch|
          projects = Project.id_in(sub_batch.where(has_vulnerabilities: true).select(:project_id))
          insert_default_branch_contexts(projects)
        end
      end

      private

      def insert_default_branch_contexts(projects)
        return if projects.blank?

        current_time = Time.current
        insert_attributes = projects.filter_map do |project|
          next if project.default_branch.blank?

          {
            project_id: project.id,
            context_name: project.default_branch,
            context_type: 1, # branch
            state: 2, # tracked
            is_default: true,
            created_at: current_time,
            updated_at: current_time
          }
        end

        SecurityProjectTrackedContext.insert_all(insert_attributes)
      end

      class SecurityProjectTrackedContext < ::SecApplicationRecord
        self.table_name = 'security_project_tracked_contexts'
      end

      module Storage
        class Hashed
          attr_accessor :container

          REPOSITORY_PATH_PREFIX = '@hashed'

          def initialize(container)
            @container = container
          end

          def base_dir
            "#{REPOSITORY_PATH_PREFIX}/#{disk_hash[0..1]}/#{disk_hash[2..3]}" if disk_hash
          end

          def disk_path
            "#{base_dir}/#{disk_hash}" if disk_hash
          end

          private

          def disk_hash
            @disk_hash ||= Digest::SHA2.hexdigest(container.id.to_s) if container.id
          end
        end

        class LegacyProject
          attr_accessor :project

          def initialize(project)
            @project = project
          end

          def disk_path
            project.full_path
          end
        end
      end

      module Routable
        extend ActiveSupport::Concern

        included do
          has_one :route, as: :source
        end

        def full_path
          route&.path || build_full_path
        end

        def build_full_path
          if parent && path
            "#{parent.full_path}/#{path}"
          else
            path
          end
        end
      end

      class Route < ::ApplicationRecord
        self.table_name = 'routes'
      end

      # This class depends on following classes
      #   GlRepository class defined in `lib/gitlab/gl_repository.rb`
      #   Repository class defined in `lib/gitlab/git/repository.rb`.
      class Repository
        FORMAT_SHA256 = 'sha256'

        def initialize(full_path, container, shard:, disk_path: nil, repo_type: ::Gitlab::GlRepository::PROJECT)
          @full_path = full_path
          @shard = shard
          @disk_path = disk_path || full_path
          @container = container
          @commit_cache = {}
          @repo_type = repo_type
        end

        def create_repository(default_branch)
          raw_repository.create_repository(default_branch, object_format: FORMAT_SHA256)
        end

        def root_ref
          raw_repository&.root_ref
        rescue ::Gitlab::Git::Repository::NoRepository
        end

        def empty?
          return true unless exists?

          !has_visible_content?
        end

        def exists?
          return false unless full_path

          raw_repository.exists?
        end

        def create_file_actions(path, content, execute_filemode: nil)
          actions = [{ action: :create, file_path: path, content: content }]
          unless execute_filemode.nil?
            actions << { action: :chmod, file_path: path,
execute_filemode: execute_filemode }
          end

          actions
        end

        def create_file(user, path, content, **options)
          actions = create_file_actions(path, content, execute_filemode: options.delete(:execute_filemode))
          commit_files(user, **options.merge(actions: actions))
        end

        def commit_files(user, **options)
          raw_repository.commit_files(user, **options.merge(sign: false))
        end

        private

        attr_reader :full_path, :shard, :disk_path, :container, :repo_type

        delegate :has_visible_content?, to: :raw_repository, private: true

        def raw_repository
          return unless full_path

          @raw_repository ||= initialize_raw_repository
        end

        def initialize_raw_repository
          ::Gitlab::Git::Repository.new(
            shard,
            "#{disk_path}.git",
            repo_type.identifier_for_container(container),
            container.full_path,
            container: container
          )
        end
      end

      class Namespace < ::ApplicationRecord
        include Routable

        self.table_name = 'namespaces'
        self.inheritance_column = :_type_disabled

        belongs_to :parent,
          class_name: '::Gitlab::BackgroundMigration::BackfillSecurityProjectTrackedContextsDefaultBranch::Namespace'
      end

      class Project < ::ApplicationRecord
        include Routable

        self.table_name = 'projects'

        belongs_to :parent,
          class_name: '::Gitlab::BackgroundMigration::BackfillSecurityProjectTrackedContextsDefaultBranch::Namespace'

        has_one :route,
          as: :source,
          class_name: '::Gitlab::BackgroundMigration::BackfillSecurityProjectTrackedContextsDefaultBranch::Route'

        def default_branch
          @default_branch ||= repository.root_ref || default_branch_from_preferences
        end

        def create_repository(default_branch)
          repository.create_repository(default_branch)
        end

        def repository
          @repository ||= Repository.new(full_path, self, shard: repository_storage, disk_path: storage.disk_path)
        end

        private

        def storage
          @storage ||=
            if hashed_repository_storage?
              Storage::Hashed.new(self)
            else
              Storage::LegacyProject.new(self)
            end
        end

        def hashed_repository_storage?
          storage_version.to_i >= 1
        end

        def default_branch_from_preferences
          ::Gitlab::CurrentSettings.default_branch_name if repository.empty?
        end
      end
    end
  end
end
