# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Getting contributedGroups of the user', feature_category: :groups_and_projects do
  include GraphqlHelpers

  let(:query) { graphql_query_for(:user, user_params, user_fields) }
  let(:user_params) { { username: user.username } }
  let(:user_fields) { 'contributedGroups { nodes { id } }' }

  let_it_be(:user) { create(:user, :with_namespace) }
  let_it_be(:current_user) { create(:user) }

  let_it_be(:public_group) { create(:group, :public, name: 'foo') }
  let_it_be(:private_group) { create(:group, :private, name: 'bar') }
  let_it_be(:internal_group) { create(:group, :internal, name: 'baz') }

  let(:path) { %i[user contributed_groups nodes] }

  before_all do
    create(:epic, group: private_group, author: user)
    create(:epic, group: internal_group, author: user)
    create(:epic, group: public_group, author: user)
  end

  it_behaves_like 'a working graphql query' do
    before do
      post_graphql(query, current_user: current_user)
    end
  end

  describe 'sorting' do
    let(:user_fields_with_sort) { "contributedGroups(sort: #{sort_parameter}) { nodes { id } }" }
    let(:query_with_sort) { graphql_query_for(:user, user_params, user_fields_with_sort) }

    context 'when sort parameter is not provided' do
      it 'returns contributed groups in default order(NAME_ASC)' do
        post_graphql(query, current_user: current_user)

        expect(graphql_data_at(*path).pluck('id')).to eq([
          private_group.to_global_id.to_s,
          internal_group.to_global_id.to_s,
          public_group.to_global_id.to_s
        ])
      end
    end

    context 'when sort parameter for id is provided' do
      context 'when ID_ASC is provided' do
        let(:sort_parameter) { 'ID_ASC' }

        it 'returns contributed groups in id ascending order' do
          post_graphql(query_with_sort, current_user: current_user)

          expect(graphql_data_at(*path).pluck('id')).to eq([
            public_group.to_global_id.to_s,
            private_group.to_global_id.to_s,
            internal_group.to_global_id.to_s
          ])
        end
      end

      context 'when ID_DESC is provided' do
        let(:sort_parameter) { 'ID_DESC' }

        it 'returns contributed groups in id descending order' do
          post_graphql(query_with_sort, current_user: current_user)

          expect(graphql_data_at(*path).pluck('id')).to eq([
            internal_group.to_global_id.to_s,
            private_group.to_global_id.to_s,
            public_group.to_global_id.to_s
          ])
        end
      end
    end
  end
end
