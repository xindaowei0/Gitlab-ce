# frozen_string_literal: true

module Resolvers
  # rubocop:disable Gitlab/BoundedContexts -- for poc
  class RelatedMrResolver < BaseResolver
    type ::Types::MergeRequestType.connection_type, null: true

    alias_method :blob, :object

    def resolve
      MergeRequest.open_mrs_for_blob(blob.path, blob.project)
    end
  end
  # rubocop:enable Gitlab/BoundedContexts
end
