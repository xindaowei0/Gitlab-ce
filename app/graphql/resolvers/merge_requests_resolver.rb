# frozen_string_literal: true

module Resolvers
  class MergeRequestsResolver < BaseMergeRequestsResolver
    type ::Types::MergeRequestType.connection_type, null: true

    NON_FILTER_ARGUMENTS = %i[sort lookahead].freeze

    accept_assignee
    accept_author
    accept_reviewer

    private

    def no_results_possible?(args)
      args.except(*NON_FILTER_ARGUMENTS).empty?
    end
  end
end
