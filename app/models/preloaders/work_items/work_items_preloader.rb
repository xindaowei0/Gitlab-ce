# frozen_string_literal: true

module Preloaders
  module WorkItems
    class WorkItemsPreloader
      attr_reader :projects, :groups, :current_user, :associations

      def initialize(nodes, current_user, associations)
        @projects = nodes.filter_map(&:project)
        project_group_ids = @projects.filter_map(&:group).map(&:id)

        # Group level work items won't have a project associated, so explicitly fetch the groups for these to preload
        group_level_ids = nodes.select { |n| n.project_id.nil? }.filter_map(&:namespace_id)

        @groups = Group.id_in(project_group_ids | group_level_ids)
        @current_user = current_user
        @associations = associations
      end

      def preload_all
        ::Preloaders::UserMaxAccessLevelInProjectsPreloader.new(projects, current_user).execute
        ::Preloaders::GroupPolicyPreloader.new(groups, current_user).execute
        ActiveRecord::Associations::Preloader.new(records: projects, associations: associations).call
      end
    end
  end
end

Preloaders::WorkItems::WorkItemsPreloader.prepend_mod
