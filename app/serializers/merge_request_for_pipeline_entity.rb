# frozen_string_literal: true

class MergeRequestForPipelineEntity < Grape::Entity
  expose :iid
  expose :merge_request_path, as: :path
  expose :title
  expose :source_branch
  expose :source_branch_path
  expose :target_branch
  expose :target_branch_path
end
