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
      Gitlab::Git::BRANCH_REF_PREFIX + ref.to_s
    elsif tag?
      Gitlab::Git::TAG_REF_PREFIX + ref.to_s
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
end
