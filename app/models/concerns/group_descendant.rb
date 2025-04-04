# frozen_string_literal: true

module GroupDescendant
  class << self
    # Merges all hierarchies of the given groups or projects into an array of
    # hashes. All ancestors need to be loaded into the given `descendants` to avoid
    # queries down the line.
    #
    # > GroupDescendant.merge_hierarchy([project, child_group, child_group2, parent])
    # => { parent => [{ child_group => project}, child_group2] }
    def build_hierarchy(descendants, hierarchy_top = nil, opts = {})
      descendants = Array.wrap(descendants).uniq
      return [] if descendants.empty?

      unless descendants.all?(GroupDescendant)
        raise ArgumentError, _('element is not a hierarchy')
      end

      all_hierarchies = descendants.map do |descendant|
        descendant.hierarchy(hierarchy_top, descendants, opts)
      end

      all_hierarchies = remove_duplicate_root_groups(all_hierarchies)

      Gitlab::Utils::MergeHash.merge(all_hierarchies)
    end

    private

    # The MergeHash utility does not support merging hashes with other objects (i.e. Group).
    # This method removes any groups that appears as both a stand alone Group and the root
    # of a hierarchy, which won't be merged otherwise.
    #
    # > remove_duplicate_root_groups([child_group, { child_group => child_group_2 }])
    # => [{ child_group => child_group_2 }]
    def remove_duplicate_root_groups(descendant_hierarchies)
      root_parent_groups = descendant_hierarchies.flat_map do |hierarchy|
        hierarchy.is_a?(Hash) ? hierarchy.keys : []
      end

      descendant_hierarchies.reject { |hierarchy| root_parent_groups.include?(hierarchy) }
    end
  end

  # Returns the hierarchy of a project or group in the from of a hash upto a
  # given top.
  #
  # Options:
  #   skip_non_preloaded_ancestors: boolean - When `true`, hierarchy expansion ends when the parent
  #                                           group is not in the preloaded ancestors.
  # > project.hierarchy
  # => { parent_group => { child_group => project } }
  def hierarchy(hierarchy_top = nil, preloaded = nil, opts = {})
    preloaded ||= ancestors_upto(hierarchy_top)
    expand_hierarchy_for_child(self, self, hierarchy_top, preloaded, opts)
  end

  private

  def expand_hierarchy_for_child(child, hierarchy, hierarchy_top, preloaded, opts = {})
    parent = hierarchy_top if hierarchy_top && child.parent_id == hierarchy_top.id
    parent ||= preloaded.detect do |possible_parent|
      possible_parent.is_a?(Group) && possible_parent.id == child.parent_id
    end

    validate_parent_is_preloaded!(child, parent, preloaded, opts)
    validate_hierarchy_top_in_tree!(parent, hierarchy_top)

    if parent && parent != hierarchy_top
      expand_hierarchy_for_child(parent, { parent => hierarchy }, hierarchy_top, preloaded, opts)
    else
      hierarchy
    end
  end

  def validate_parent_is_preloaded!(child, parent, preloaded, opts)
    return if child.parent_id.nil? || parent.present? || opts[:skip_non_preloaded_ancestors]

    exception = ArgumentError.new <<~MSG
      Parent was not preloaded for child when rendering group hierarchy.
      This error is not user facing, but causes a +1 query.
    MSG
    exception.set_backtrace(caller)

    extras = {
      parent: child.parent.inspect,
      child: child.inspect,
      preloaded: preloaded.map(&:full_path),
      issue_url: 'https://gitlab.com/gitlab-org/gitlab-foss/issues/49404'
    }

    Gitlab::ErrorTracking.track_and_raise_for_dev_exception(exception, extras)
  end

  def validate_hierarchy_top_in_tree!(parent, hierarchy_top)
    return if parent.present? || hierarchy_top.nil?

    raise ArgumentError, _('specified top is not part of the tree')
  end
end
