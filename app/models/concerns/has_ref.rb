# frozen_string_literal: true

module HasRef
  extend ActiveSupport::Concern

  def branch?
    !tag? && !merge_request?
  end

  def git_ref
    if merge_request?
      merge_request.ref_path
    elsif branch?
      git_branch_ref
    elsif tag?
      git_tag_ref
    end
  end

  def ref_type
    if merge_request?
      'merge_request'
    elsif branch?
      'branch'
    elsif tag?
      'tag'
    end
  end

  def refspec
    spec = []

    if merge_request?
      spec << "+#{merge_request.ref_path}:#{merge_request.ref_path}"
    end

    if git_depth > 0
      if branch?
        spec << "+#{git_branch_ref}:refs/remotes/origin/#{ref.to_s}"
      elsif tag?
        spec << "+#{git_tag_ref}:#{git_tag_ref}"
      end
    else
      if branch? || tag?
        spec << '+refs/heads/*:refs/remotes/origin/*'
        spec << '+refs/tags/*:refs/tags/*'
      end
    end

    spec
  end

  private

  def git_branch_ref
    Gitlab::Git::BRANCH_REF_PREFIX + ref.to_s
  end

  def git_tag_ref
    Gitlab::Git::TAG_REF_PREFIX + ref.to_s
  end
end
