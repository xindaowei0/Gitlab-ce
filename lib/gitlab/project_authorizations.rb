# frozen_string_literal: true

# This class relies on Common Table Expressions to efficiently get all data,
# including data for nested groups.
module Gitlab
  class ProjectAuthorizations
    include UserAuthorizationsQueryHelpers

    attr_reader :user

    # user - The User object for which to calculate the authorizations.
    def initialize(user)
      @user = user
    end

    def calculate
      cte = recursive_cte
      cte_alias = cte.table.alias(Group.table_name)

      ProjectAuthorization
        .unscoped
        .with
        .recursive(cte.to_arel)
        .select_from_union(relations(cte_alias: cte_alias))
    end

    private

    # Builds a recursive CTE that gets all the groups the current user has
    # access to, including any nested groups and any shared groups.
    def recursive_cte
      cte = Gitlab::SQL::RecursiveCTE.new(:namespaces_cte)

      # Namespaces the user is a member of.
      cte << user.groups_with_active_memberships
        .select([namespaces_table[:id], members_table[:access_level]])
        .except(:order)

      # Namespaces shared with any of the group
      cte << Group.select([namespaces_table[:id],
        least(
          members_table[:access_level],
          group_links_table[:group_access],
          'access_level'
        )])
                  .joins(join_group_group_links)
                  .joins(join_members_on_group_group_links)

      # Sub groups of any groups the user is a member of.
      cte << Group.select([
        namespaces_table[:id],
        greatest(members_table[:access_level], cte.table[:access_level], 'access_level')
      ])
              .joins(join_cte(cte))
              .joins(join_members_on_namespaces)
              .except(:order)

      cte
    end

    # Builds a LEFT JOIN to join optional memberships onto the CTE.
    def join_group_group_links
      cond = group_links_table[:shared_group_id].eq(namespaces_table[:id])
      Arel::Nodes::InnerJoin.new(group_links_table, Arel::Nodes::On.new(cond))
    end

    def relations(cte_alias:)
      [
        user.projects_with_active_memberships.select_for_project_authorization,
        user.personal_projects.select_project_owner_for_project_authorization,
        projects_belonging_directy_to_any_groups_user_has_access_to(cte_alias: cte_alias),
        projects_shared_with_namespaces_user_has_access_to(cte_alias: cte_alias)
      ]
    end

    def projects_shared_with_namespaces_user_has_access_to(cte_alias:)
      Namespace
        .unscoped
        .select([
          project_links_table[:project_id],
          least(cte_alias[:access_level], project_links_table[:group_access], 'access_level')
        ])
          .from(cte_alias)
          .joins('INNER JOIN project_group_links ON project_group_links.group_id = namespaces.id')
          .joins('INNER JOIN projects ON projects.id = project_group_links.project_id')
          .joins('INNER JOIN namespaces p_ns ON p_ns.id = projects.namespace_id')
          .where('p_ns.share_with_group_lock IS FALSE')
    end

    def projects_belonging_directy_to_any_groups_user_has_access_to(cte_alias:)
      Namespace
        .unscoped
        .select([alias_as_column(projects_table[:id], 'project_id'),
          cte_alias[:access_level]])
        .from(cte_alias)
        .joins(:projects)
    end
  end
end
