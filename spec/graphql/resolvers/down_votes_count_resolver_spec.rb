# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::DownVotesCountResolver, feature_category: :team_planning do
  include GraphqlHelpers

  describe '#resolve' do
    let_it_be(:guest) { create(:user) }
    let_it_be(:non_member) { create(:user) }
    let_it_be(:project) { create(:project, :private, guests: guest) }
    let_it_be(:issue) { create(:issue, project: project) }
    let_it_be(:downvote) { create_list(:award_emoji, 2, :downvote, awardable: issue) }

    specify do
      expect(described_class).to have_nullable_graphql_type(GraphQL::Types::Int)
    end

    context 'when user has read access to the object' do
      subject(:downvote_count) { batch_sync { resolve_down_votes_count(issue, guest) } }

      it 'returns the number of discussions for the work item' do
        expect(downvote_count).to eq(2)
      end
    end

    context 'when user does not have read access to the object' do
      subject(:downvote_count) { batch_sync { resolve_down_votes_count(issue, non_member) } }

      it 'returns 0' do
        expect(downvote_count).to eq(0)
      end
    end
  end

  def resolve_down_votes_count(obj, user)
    resolve(described_class, obj: obj, ctx: { current_user: user })
  end
end
