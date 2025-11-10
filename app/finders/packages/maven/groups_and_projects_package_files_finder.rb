# frozen_string_literal: true

module Packages
  module Maven
    class GroupsAndProjectsPackageFilesFinder
      MAX_IDS_COUNT = 20

      def initialize(relative_path:, project_ids: [], group_ids: [])
        @project_ids = project_ids
        @group_ids = group_ids
        @relative_path = relative_path
      end

      def execute
        return ::Packages::PackageFile.none unless valid?

        ::Packages::PackageFile
          .installable
          .for_package_ids(packages)
          .with_file_name(filename)
          .limit_recent(MAX_IDS_COUNT)
      end

      private

      attr_reader :project_ids, :group_ids, :relative_path

      def valid?
        return false if project_ids.blank? && group_ids.blank?
        return false if project_ids.size + group_ids.size > MAX_IDS_COUNT
        return false unless path.present? && filename.present?

        true
      end

      def packages
        ::Packages::Maven::Package
          .for_projects(projects.select(:id))
          .installable
          .only_maven_packages_with_path(path, use_cte: true)
      end

      def projects
        Project.id_in(project_ids)
          .or(
            Project.id_in(Project.by_any_overlap_with_traversal_ids(group_ids))
          )
      end

      def path
        relative_path.rpartition('/').first
      end

      def filename
        relative_path.rpartition('/').last
      end
    end
  end
end
