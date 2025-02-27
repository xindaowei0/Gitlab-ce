# frozen_string_literal: true

module Gitlab
  module UserAuthorizationsQueryHelpers
    private

    # Builds an INNER JOIN to join namespaces onto the CTE.
    def join_cte(cte)
      cond = cte.table[:id].eq(namespaces_table[:parent_id])

      Arel::Nodes::InnerJoin.new(cte.table, Arel::Nodes::On.new(cond))
    end

    # Builds a LEFT JOIN to join optional memberships onto the CTE.
    def join_members_on_namespaces
      cond = members_table[:source_id]
        .eq(namespaces_table[:id])
        .and(members_table[:source_type].eq('Namespace'))
        .and(members_table[:requested_at].eq(nil))
        .and(members_table[:user_id].eq(user.id))
        .and(members_table[:state].eq(::Member::STATE_ACTIVE))
        .and(members_table[:access_level].gt(Gitlab::Access::MINIMAL_ACCESS))

      Arel::Nodes::OuterJoin.new(members_table, Arel::Nodes::On.new(cond))
    end

    def join_members_on_group_group_links
      cond = group_links_table[:shared_with_group_id].eq(members_table[:source_id])
                    .and(members_table[:source_type].eq('Namespace'))
                    .and(members_table[:requested_at].eq(nil))
                    .and(members_table[:user_id].eq(user.id))
                    .and(members_table[:state].eq(::Member::STATE_ACTIVE))
                    .and(members_table[:access_level].gt(Gitlab::Access::MINIMAL_ACCESS))
      Arel::Nodes::InnerJoin.new(members_table, Arel::Nodes::On.new(cond))
    end

    def greatest(left, right, column_alias)
      sql_function('GREATEST', [left, right], column_alias)
    end

    def least(left, right, column_alias)
      sql_function('LEAST', [left, right], column_alias)
    end

    def sql_function(name, args, column_alias)
      alias_as_column(Arel::Nodes::NamedFunction.new(name, args), column_alias)
    end

    def alias_as_column(value, alias_to)
      Arel::Nodes::As.new(value, Arel::Nodes::SqlLiteral.new(alias_to))
    end

    def group_links_table
      GroupGroupLink.arel_table
    end

    def members_table
      Member.arel_table
    end

    def namespaces_table
      Namespace.arel_table
    end

    def projects_table
      Project.arel_table
    end

    def project_links_table
      ProjectGroupLink.arel_table
    end
  end
end
