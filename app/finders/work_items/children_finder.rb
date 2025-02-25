# frozen_string_literal: true

module WorkItems
  class ChildrenFinder < WorkItemsFinder
    include Gitlab::Utils::StrongMemoize

    def params_class
      self.class.const_get(:Params, false)
    end

    override :init_collection
    def init_collection
      return klass.none unless params.parent

      params.parent.work_item_children_by_relative_position
    end

    override :by_parent
    def by_parent(items)
      return items if params.user_can_see_all_issuables?

      group_namespaces = children_group_namespaces(items)
      project_namespaces = children_project_namespaces(items)

      namespaces =
        if group_namespaces.any? && project_namespaces.any?
          Namespace.from_union([group_namespaces, project_namespaces], remove_duplicates: false)
        elsif group_namespaces.any?
          group_namespaces
        elsif project_namespaces.any?
          Namespace.id_in(project_namespaces)
        else
          Namespace.none
        end

      return items.none if namespaces.empty?

      items.in_namespaces_with_cte(namespaces)
    end

    override :sort
    def sort(items)
      if params[:sort] == 'relative_position'
        items
      else
        super
      end
    end

    private

    def children_group_namespaces(items)
      groups = Group.id_in(items.filter_map(&:namespace_id))

      return Group.none if groups.empty?

      related_groups_with_access(groups).select(:id)
    end

    def children_project_namespaces(items)
      projects = Project.id_in(items.filter_map(&:project_id))

      projects
        .public_or_visible_to_user(current_user, ProjectFeature.required_minimum_access_level(klass.base_class))
        .with_feature_available_for_user(klass.base_class, current_user)
        .select(:project_namespace_id)
    end
  end
end
