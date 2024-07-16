# frozen_string_literal: true

module GroupsFilter
  private

  def by_search(groups)
    return groups unless params[:search].present?

    groups.search(params[:search], include_parents: params[:parent].blank?)
  end

  # rubocop: disable CodeReuse/ActiveRecord -- fetch group with min access level
  def groups_with_min_access_level
    current_user
      .groups
      .where('members.access_level >= ?', params[:min_access_level])
      .self_and_descendants
  end
  # rubocop: enable CodeReuse/ActiveRecord

  def min_access_level?
    current_user && params[:min_access_level].present?
  end

  def sort(groups)
    return groups.order_id_desc unless params[:sort]

    groups.sort_by_attribute(params[:sort])
  end

  def by_visibility(groups)
    return groups unless params[:visibility]

    groups.by_visibility_level(params[:visibility])
  end
end
