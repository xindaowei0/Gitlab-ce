# frozen_string_literal: true

class TreePresenter < Gitlab::View::Presenter::Delegated # rubocop:todo Gitlab/NamespacedClass -- Tree is not namespaced
  presents Tree, as: :tree

  def trees
    Gitlab::Graphql::Representation::TreeEntry.decorate(tree.trees, tree.repository)
  end

  def submodules
    Gitlab::Graphql::Representation::SubmoduleTreeEntry.decorate(tree.submodules, tree)
  end

  def blobs
    Gitlab::Graphql::Representation::TreeEntry.decorate(tree.blobs, tree.repository)
  end

  def permalink_path
    unless tree.sha.present?
      raise Gitlab::Graphql::Errors::ArgumentError,
        "Missing commit SHA for tree; cannot generate permalink."
    end

    project = tree.repository.project
    commit = tree.repository.commit(tree.sha)
    path = tree.path.presence

    full_path = path.present? ? File.join(commit.sha, path) : commit.sha

    Gitlab::Routing.url_helpers.project_tree_path(project, full_path)
  end
end
