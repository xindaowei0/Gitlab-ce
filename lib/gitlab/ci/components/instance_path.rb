# frozen_string_literal: true

module Gitlab
  module Ci
    module Components
      class InstancePath
        include Gitlab::Utils::StrongMemoize
        include ::Gitlab::LoopHelpers

        SHORTHAND_SEMVER_PATTERN = /^\d+(\.\d+)?$/
        LATEST = '~latest'

        class << self
          def match?(address)
            valid_address?(address) && same_host?(address) && project_exists?(address)
          end

          def find_project(full_path)
            Project.find_by_full_path(project_full_path(full_path), follow_redirects: true)
          end

          def project_full_path(full_path)
            project_with_component_path = full_path.delete_prefix(fqdn_prefix)
            extract_project_path(project_with_component_path)
          end

          def fqdn_prefix
            "#{Gitlab.config.gitlab_ci.server_fqdn}/"
          end

          private

          def valid_address?(address)
            address.include?('@')
          end

          def same_host?(address)
            address.start_with?(fqdn_prefix)
          end

          # We check if the project exists because the project may be in another Cell.
          # If so, we'll use `ExternalPath` instead.
          def project_exists?(address)
            full_path, _version = address.to_s.split('@', 2)

            find_project(full_path)
          end

          # Given a path like "my-org/sub-group/the-project/the-component"
          # we expect that the last `/` is the separator between the project full path and the
          # component name.
          def extract_project_path(path)
            return if path.start_with?('/') # invalid project full path.

            index = path.rindex('/') # find index of last `/` in the path
            return unless index

            path[0..index - 1]
          end
        end

        def initialize(address:)
          @full_path, @version = address.to_s.split('@', 2)
        end

        def fetch_content!(current_user:)
          return unless project
          return unless sha
          return unless component_name

          raise Gitlab::Access::AccessDeniedError unless Ability.allowed?(current_user, :download_code, project)

          component_project = ::Ci::Catalog::ComponentsProject.new(project, sha)
          component_project.fetch_component(component_name)
        end

        def project
          self.class.find_project(full_path)
        end
        strong_memoize_attr :project

        def sha
          return unless project

          find_version_sha(version)
        end
        strong_memoize_attr :sha

        def component_name
          return unless project

          full_path.delete_prefix("#{self.class.fqdn_prefix}#{self.class.project_full_path(full_path)}/")
        end
        strong_memoize_attr :component_name

        def invalid_usage_for_latest?
          @version == LATEST && project && project.catalog_resource.nil?
        end

        private

        attr_reader :full_path, :version

        def find_version_sha(version)
          return find_latest_sha if version == LATEST

          sha_by_shorthand_semver(version) || sha_by_released_tag(version) || sha_by_ref(version)
        end

        def find_latest_sha
          return unless project.catalog_resource

          project.catalog_resource.versions.latest&.sha
        end

        def sha_by_shorthand_semver(version)
          return unless version.match?(SHORTHAND_SEMVER_PATTERN)
          return unless project.catalog_resource

          major, minor = version.split(".")
          project.catalog_resource.versions.latest(major, minor)&.sha
        end

        def sha_by_released_tag(version)
          project.releases.find_by_tag(version)&.sha
        end

        def sha_by_ref(version)
          project.commit(version)&.id
        end
      end
    end
  end
end
