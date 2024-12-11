# frozen_string_literal: true

module GroupTree
  # rubocop:disable Gitlab/ModuleWithInstanceVariables
  # rubocop: disable CodeReuse/ActiveRecord
  def render_group_tree(groups)
    groups = groups
      .id_not_in(current_user.minimal_access_groups)
      .sort_by_attribute(@sort = params[:sort])

    groups = if params[:filter].present?
               filtered_groups_with_ancestors(groups)
             elsif params[:parent_id].present?
               groups.where(parent_id: params[:parent_id]).page(params[:page])
             else
               first_ancestors(groups).page(params[:page])
             end

    @groups = groups.with_selects_for_list(archived: params[:archived])

    respond_to do |format|
      format.html
      format.json do
        serializer = GroupChildSerializer.new(current_user: current_user)
                       .with_pagination(request, response)
        serializer.expand_hierarchy if params[:filter].present?
        render json: serializer.represent(@groups)
      end
    end
    # rubocop:enable Gitlab/ModuleWithInstanceVariables
  end
  # rubocop: enable CodeReuse/ActiveRecord

  # rubocop: disable CodeReuse/ActiveRecord
  def filtered_groups_with_ancestors(groups)
    filtered_groups = groups.search(params[:filter]).page(params[:page])

    # We find the ancestors by ID of the search results here.
    # Otherwise the ancestors would also have filters applied,
    # which would cause them not to be preloaded.
    #
    # Pagination needs to be applied before loading the ancestors to
    # make sure ancestors are not cut off by pagination.
    Group.where(id: filtered_groups.select(:id)).self_and_ancestors
  end
  # rubocop: enable CodeReuse/ActiveRecord

  # From a collection of groups, return the first ancestor of each branch.
  def first_ancestors(groups)
     groups_cte = groups.as_cte(:namespaces)

     ancestor_with_matching_id = Group
       .select(1)
       .from('namespaces ns2')
       .where('ns2.id = ANY(namespaces.traversal_ids[1:array_length(namespaces.traversal_ids, 1) - 1])')

     Group
       .with(groups_cte.to_arel)
       .from(groups_cte.table)
       .where('NOT EXISTS (?)', ancestor_with_matching_id)
  end
end
