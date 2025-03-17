# frozen_string_literal: true

module Resolvers
  class DownVotesCountResolver < Resolvers::AwardEmoji::BaseVotesCountResolver
    type GraphQL::Types::Int, null: true

    def resolve
      return 0 unless authorized_resource?(object)

      votes_batch_loader.load_downvotes(object)
    end
  end
end
