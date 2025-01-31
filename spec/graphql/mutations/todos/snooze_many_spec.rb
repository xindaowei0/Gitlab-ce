# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Todos::SnoozeMany, feature_category: :notifications do
  include GraphqlHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:other_user) { create(:user) }
  let_it_be(:todo1) { create(:todo, user: user, author: other_user, state: :pending) }
  let_it_be(:todo2) { create(:todo, user: user, author: other_user, state: :pending) }
  let_it_be(:done_todo) { create(:todo, user: user, author: other_user, state: :done) }

  let(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }
  let(:snooze_until) { 1.day.from_now }
  let(:snoozing_service) { instance_double(::Todos::SnoozingService) }

  let(:current_user) { user }

  describe '#process_todos' do
    before do
      allow(::Todos::SnoozingService).to receive(:new).and_return(snoozing_service)
      allow(snoozing_service).to receive(:snooze_todos).and_return(true)
    end

    it 'calls snooze_todos on the SnoozingService with correct arguments' do
      todos = [todo1, todo2]

      expect(snoozing_service).to receive(:snooze_todos).with(todos, snooze_until)

      mutation.resolve(ids: [global_id_of(todo1), global_id_of(todo2)], snooze_until: snooze_until)
    end

    it 'returns the ids of processed todos' do
      result = mutation.resolve(ids: [global_id_of(todo1)], snooze_until: snooze_until)

      expect(result[:updated_ids]).to contain_exactly(todo1.id)
    end
  end

  describe '#todo_state_to_find' do
    it 'returns :pending' do
      expect(mutation.send(:todo_state_to_find)).to eq(:pending)
    end
  end

  describe 'mutation execution' do
    it 'only updates pending todos' do
      result = mutation.resolve(
        ids: [global_id_of(todo1), global_id_of(done_todo)],
        snooze_until: snooze_until
      )

      expect(result[:todos]).to contain_exactly(todo1)
      expect(todo1.reload.snoozed_until).to be_within(1.second).of(snooze_until)
      expect(done_todo.reload.snoozed_until).to be_nil
    end
  end
end
