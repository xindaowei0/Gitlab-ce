# frozen_string_literal: true

module Resolvers
  class UpVotesCountResolver < Resolvers::AwardEmoji::BaseVotesCountResolver
    type GraphQL::Types::Int, null: true

    def resolve
      return 0 unless authorized_resource?(object)

      votes_batch_loader.load_upvotes(object)
    end
  end
end
