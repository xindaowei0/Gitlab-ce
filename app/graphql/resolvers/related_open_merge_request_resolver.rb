# frozen_string_literal: true

module Resolvers
  class RelatedOpenMergeRequestResolver < BaseResolver
    type ::Types::MergeRequestType.connection_type, null: true

    alias_method :blob, :object

    delegate :project, to: :blob

    def resolve
      project
        .merge_requests
        .open_merge_requests_for_path(blob.path, project.default_branch_or_main)
    end
  end
end
