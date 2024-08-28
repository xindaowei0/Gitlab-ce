# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Todos::UnSnooze, feature_category: :notifications do
  include GraphqlHelpers

  let_it_be(:project) { create(:project) }
  let_it_be(:issue) { create(:issue, project: project) }
  let_it_be(:current_user) { create(:user, developer_of: project) }
  let_it_be(:author) { create(:user) }

  let_it_be(:todo1) { create(:todo, user: current_user, author: author, state: :pending, target: issue) }

  let(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }

  specify { expect(described_class).to require_graphql_authorizations(:update_todo) }

  describe '#resolve' do
    it 'returns the todo' do
      result = un_snooze_mutation(todo1)
      todo = result[:todo]

      expect(todo.id).to eq(todo1.id)
    end
  end

  def un_snooze_mutation(todo)
    mutation.resolve(id: global_id_of(todo))
  end
end
