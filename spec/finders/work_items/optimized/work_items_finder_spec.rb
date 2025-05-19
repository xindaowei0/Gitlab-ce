# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::Optimized::WorkItemsFinder, feature_category: :team_planning do
  using RSpec::Parameterized::TableSyntax

  before do
    # Enabling as the flag is explicitly turned off for the whole test suite
    stub_feature_flags(work_items_optimized_in_query: true)
  end

  shared_examples 'does not use the InOperatorOptimization::QueryBuilder' do
    it 'uses the InOperatorOptimization::QueryBuilder' do
      expect(Gitlab::Pagination::Keyset::InOperatorOptimization::QueryBuilder).not_to receive(:new)

      expect(subject).not_to be_empty
    end
  end

  shared_examples 'returns same data as WorkItemsFinder' do
    let(:work_items_finder_result) { ::WorkItems::WorkItemsFinder.new(current_user, params).execute }

    it 'returns the same data in the same order using InOperatorOptimization::QueryBuilder' do
      expect(Gitlab::Pagination::Keyset::InOperatorOptimization::QueryBuilder).to receive(:new).and_call_original

      expect(subject).not_to be_empty
      expect(subject.ids).to eq(work_items_finder_result.ids)
    end
  end

  context 'with optimized query' do
    let_it_be(:group) { create(:group) }
    let_it_be(:subgroup) { create(:group, parent: group) }
    let_it_be(:project1) { create(:project, group: group) }
    let_it_be(:project2) { create(:project) }
    let_it_be(:author) { create(:user, maintainer_of: group) }

    let_it_be(:project_work_item1) { create(:work_item, project: project1, upvotes_count: 100, author: author) }
    let_it_be(:project_work_item2) { create(:work_item, project: project2, upvotes_count: 20, author: author) }
    let_it_be(:confidential_project_work_item3) do
      create(:work_item, project: project2, upvotes_count: 30, author: author)
    end

    let_it_be(:confidential_group_work_item1) do
      create(:work_item, :closed, :confidential, namespace: group, upvotes_count: 10, author: author, closed_by: author)
    end

    let_it_be(:group_work_item1) do
      create(:work_item, namespace: group, confidential: true, upvotes_count: 10, author: author)
    end

    let_it_be(:maintainer) { create(:user, maintainer_of: group) }
    let_it_be(:developer) { create(:user, developer_of: [project1, project2]) }
    let_it_be(:guest) { create(:user, guest_of: [project1, project2]) }

    let(:current_user) { maintainer }
    let(:params) { { group_id: group.id, include_descendants: true } }

    subject(:execute) { described_class.new(current_user, params).execute }

    context 'for group-level work items' do
      context 'when user is maintainer' do
        let(:current_user) { maintainer }

        it_behaves_like 'returns same data as WorkItemsFinder'
      end

      context 'when user is developer' do
        let(:current_user) { developer }

        it_behaves_like 'returns same data as WorkItemsFinder'
      end

      context 'when user is guest' do
        let(:current_user) { guest }

        it_behaves_like 'returns same data as WorkItemsFinder'
      end

      context 'when using supported sort options' do
        where(:sort) do
          WorkItems::Optimized::WorkItemsFinder::SUPPORTED_SORT_OPTIONS
        end

        with_them do
          let(:params) { { group_id: group.id, sort: sort, include_descendants: true } }

          it_behaves_like 'returns same data as WorkItemsFinder'
        end
      end

      context 'when using unsupported sort options' do
        let(:params) { { group_id: group.id, sort: 'title_desc', include_descendants: true } }

        it_behaves_like 'does not use the InOperatorOptimization::QueryBuilder'
      end

      context 'when using supported filters' do
        context 'when filtering for opened work items' do
          let(:params) do
            { group_id: group.id, include_descendants: true, state: 'opened', author_id: author.id }
          end

          it_behaves_like 'returns same data as WorkItemsFinder'
        end

        context 'when filtering for closed work items' do
          let(:params) do
            { group_id: group.id, include_descendants: true, state: 'closed', author_id: author.id,
              closed_by_id: author.id, confidential: true }
          end

          it_behaves_like 'returns same data as WorkItemsFinder'
        end
      end
    end

    context 'when it can not use optimized query' do
      context 'when feature flag is turned off' do
        before do
          stub_feature_flags(work_items_optimized_in_query: false)
        end

        it_behaves_like 'does not use the InOperatorOptimization::QueryBuilder'
      end
    end
  end

  context 'when using the existing Finder specs' do
    include_context 'Issues or WorkItems Finder context', :work_item

    it_behaves_like 'issues or work items finder', :work_item, '{Issues|WorkItems}Finder#execute context'

    context 'with group parameter' do
      include_context '{Issues|WorkItems}Finder#execute context', :work_item

      it_behaves_like 'work items finder group parameter'
    end
  end
end
