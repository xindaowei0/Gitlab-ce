# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Todos::Destroy::DeleteTodosForMissingTargetsService, feature_category: :notifications do
  describe '#execute' do
    let_it_be(:user) { create(:user) }
    let_it_be(:other_user) { create(:user) }
    let_it_be(:project) { create(:project) }
    let_it_be(:remaining_issue) { create(:issue, project: project) }
    let_it_be(:missing_mr) { create(:merge_request, source_project: project, target_project: project).delete }
    let_it_be(:missing_issue) { create(:issue, project: project).delete }
    let_it_be(:missing_issue_2) { create(:issue, project: project).delete }

    def gen_todos
      [
        create(:todo, :pending, project: project, target: remaining_issue, user: user),
        create(:todo, :pending, project: project, target: missing_mr, user: user),
        create(:todo, :done, project: project, target: missing_mr, user: user),
        create(:todo, :done, project: project, target: missing_issue_2, user: other_user),
        create(:todo, :pending, project: project, target: missing_issue, user: other_user),
        create(:todo, :done, project: project, target: missing_issue, user: other_user)
      ].map(&:reload)
    end

    context 'for missing targets' do
      let!(:todos) { gen_todos }

      it 'deletes todos' do
        expect { described_class.new(todos).execute }.to change { Todo.count }.by(-5)
      end

      it 'invalidates todos cache counts of todo users', :use_clean_rails_redis_caching do
        expect { described_class.new(todos).execute }
          .to change { user.todos_pending_count }.from(2).to(1)
                                                 .and change { other_user.todos_pending_count }.from(1).to(0)
      end

      it 'more todos do not lead to more queries' do
        control = ActiveRecord::QueryRecorder.new { described_class.new(todos).execute }

        # Create more todos for the deleted targets
        new_todos = described_class.new gen_todos + gen_todos

        expect { new_todos.execute }.not_to exceed_query_limit(control)
      end
    end

    it 'does not error for non-existing target' do
      todo = create(:todo, :pending, project: project, target: missing_issue, user: user).reload
      allow(todo).to receive(:target_type).and_return('NonExistingTargetType')

      expect { described_class.new([todo]).execute }.not_to raise_error
    end
  end
end
