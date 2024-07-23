# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::CustomEmoji::Create, feature_category: :api do
  include GraphqlHelpers
  let_it_be(:group) { create(:group) }
  let_it_be(:user) { create(:user, developer_of: group) }
  let(:query) { GraphQL::Query.new(empty_schema, document: nil, context: {}, variables: {}) }
  let(:context) { GraphQL::Query::Context.new(query: query, values: { current_user: user }) }

  let(:args) { { group_path: group.full_path, name: 'tanuki', file: 'https://about.gitlab.com/images/press/logo/png/gitlab-icon-rgb.png' } }

  describe '#resolve' do
    subject(:resolve) { described_class.new(object: nil, context: context, field: nil).resolve(**args) }

    it 'creates the custom emoji' do
      expect { resolve }.to change(CustomEmoji, :count).by(1)
    end

    it 'sets the creator to be the user who added the emoji' do
      resolve

      expect(CustomEmoji.last.creator).to eq(user)
    end
  end
end
