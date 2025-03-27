# frozen_string_literal: true

module Types
  module MergeRequests
    class UnionedMergeRequestFilterInputType < BaseInputObject
      graphql_name 'UnionedMergeRequestFilterInput'

      argument :reviewer_wildcard_id, ::Types::ReviewerWildcardIdEnum,
        required: false,
        description: 'Filter by reviewer presence. Incompatible with reviewerUsername.'

      argument :review_states, [::Types::MergeRequestReviewStateEnum],
        required: false,
        description: 'Reviewer states of the merge request.'

      argument :assignee_usernames, [GraphQL::Types::String],
        required: false,
        description: 'Filters MRs that are assigned to at least one of the given users.'
    end
  end
end
