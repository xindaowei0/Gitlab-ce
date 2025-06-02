# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::WorkItemsFinder, feature_category: :team_planning do
  include_context 'Issues or WorkItems Finder context', :work_item

  it_behaves_like 'issues or work items finder', :work_item, '{Issues|WorkItems}Finder#execute context'

  context 'with group parameter' do
    include_context '{Issues|WorkItems}Finder#execute context', :work_item

    it_behaves_like 'work items finder group parameter'
  end

  context 'with start and end date filtering' do
    include_context '{Issues|WorkItems}Finder#execute context', :work_item

    let(:scope) { 'all' }
    let(:params) { { start_date: '2020-08-12', end_date: '2020-08-14', group_id: group.id } }

    context 'when namespace level work items are disabled' do
      before do
        stub_feature_flags(namespace_level_work_items: false)
        group.add_developer(user)
      end

      let_it_be(:work_item1) { create(:work_item, project: project1) }
      let_it_be(:work_item2) { create(:work_item, project: project1) }

      let_it_be(:date_source1) do
        create(:work_items_dates_source, work_item: work_item1, start_date: '2020-08-13', due_date: '2020-08-15')
      end

      let_it_be(:date_source2) do
        create(:work_items_dates_source, work_item: work_item2, start_date: '2020-08-16', due_date: '2020-08-20')
      end

      it 'does not attempt to filter by timeframe' do
        expect(items).to include(work_item1, work_item2)
      end
    end

    context 'when namespace level work items are enabled' do
      before do
        stub_feature_flags(namespace_level_work_items: true, work_item_epics: true)
        group.add_developer(user)
      end

      let_it_be(:work_item1) { create(:work_item, :group_level, :epic, namespace: group) }
      let_it_be(:work_item2) { create(:work_item, :group_level, :epic, namespace: group) }

      it 'does not return work items without a dates source' do
        expect(items).to be_empty
      end

      context 'when work item start and due dates are both present' do
        let_it_be(:date_source1) do
          create(:work_items_dates_source, work_item: work_item1, start_date: '2020-08-13', due_date: '2020-08-15')
        end

        let_it_be(:date_source2) do
          create(:work_items_dates_source, work_item: work_item2, start_date: '2020-08-16', due_date: '2020-08-20')
        end

        it 'returns only work items within timeframe' do
          expect(items).to contain_exactly(work_item1)
        end
      end

      context 'when only start date or due date is present' do
        let_it_be(:date_source_only_start) do
          create(:work_items_dates_source, work_item: work_item1, start_date: '2020-08-12', due_date: nil)
        end

        let_it_be(:date_source_only_due) do
          create(:work_items_dates_source, work_item: work_item2, start_date: nil, due_date: '2020-08-14')
        end

        it 'returns only work items within timeframe' do
          expect(items).to contain_exactly(work_item1, work_item2)
        end
      end
    end

    context 'when using parent_ids filter' do
      let(:scope) { 'all' }

      context 'when user has access to child item' do
        let_it_be(:child_item1) { create(:work_item, project: project1) }
        let_it_be(:parent_item1) { create(:work_item, :epic, project: project1) }

        let(:params) { { work_item_parent_ids: [parent_item1.id] } }

        before do
          create(:parent_link, work_item_parent: parent_item1, work_item: child_item1)
        end

        it 'returns corresponding child work items' do
          expect(items).to contain_exactly(child_item1)
        end
      end

      context 'when filtering by parent item from different project' do
        let_it_be(:another_project) { create(:project) }
        let_it_be(:child_item2) { create(:work_item, project: project1) }
        let_it_be(:parent_item2) { create(:work_item, :epic, project: another_project) }

        let(:params) { { work_item_parent_ids: [parent_item2.id] } }

        before do
          create(:parent_link, work_item_parent: parent_item2, work_item: child_item2)
        end

        it 'returns corresponding child work items' do
          expect(items).to contain_exactly(child_item2)
        end
      end

      context 'when filtering by multiple parent items' do
        let_it_be(:child_item3) { create(:work_item, project: project1) }
        let_it_be(:child_item4) { create(:work_item, project: project1) }

        let_it_be(:parent_item3) { create(:work_item, :epic, project: project1) }
        let_it_be(:parent_item4) { create(:work_item, :epic, project: project1) }

        let(:params) { { work_item_parent_ids: [parent_item3.id, parent_item4.id] } }

        before do
          create(:parent_link, work_item_parent: parent_item3, work_item: child_item3)
          create(:parent_link, work_item_parent: parent_item4, work_item: child_item4)
        end

        it 'returns corresponding child work items' do
          expect(items).to contain_exactly(child_item3, child_item4)
        end
      end

      context 'when user does not have access to child items' do
        let_it_be(:confidential_work_item) { create(:work_item, confidential: true, project: project1) }
        let_it_be(:parent_item5) { create(:work_item, :epic, confidential: true, project: project1) }

        let(:search_user) { user2 }
        let(:params) { { work_item_parent_ids: [parent_item5.id] } }

        before do
          create(:parent_link, work_item_parent: parent_item5, work_item: confidential_work_item)
        end

        it 'does not return those items' do
          expect(items).to be_empty
        end
      end

      context 'when user does not have access to child and parent items' do
        let_it_be(:private_project) { create(:project, :private) }
        let_it_be(:private_work_item) { create(:work_item, project: private_project) }
        let_it_be(:private_parent_item) { create(:work_item, :epic, project: private_project) }

        let(:search_user) { user2 }
        let(:params) { { work_item_parent_ids: [private_parent_item.id] } }

        before do
          create(:parent_link, work_item_parent: private_parent_item, work_item: private_work_item)
        end

        it 'does not return those items' do
          expect(items).to be_empty
        end
      end
    end

    context 'when using parent wildcard filters' do
      include_context '{Issues|WorkItems}Finder#execute context', :work_item

      let(:scope) { 'all' }
      let(:params) { { start_date: '2020-08-12', end_date: '2020-08-14', group_id: group.id } }

      let_it_be(:parent_item) { create(:work_item, :epic, project: project1) }
      let_it_be(:another_parent) { create(:work_item, :epic, project: project1) }

      let_it_be(:child_with_parent) { create(:work_item, project: project1) }
      let_it_be(:another_child_with_parent) { create(:work_item, project: project1) }
      let_it_be(:orphan_work_item) { create(:work_item, project: project1) }

      before do
        create(:parent_link, work_item_parent: parent_item, work_item: child_with_parent)
        create(:parent_link, work_item_parent: another_parent, work_item: another_child_with_parent)
      end

      context 'with parent_wildcard_id ANY' do
        let(:params) { { work_item_parent_wildcard_id: 'any', include_descendants: true } }

        it 'returns only work items with parents' do
          expect(items).to contain_exactly(child_with_parent, another_child_with_parent)
          expect(items).not_to include(orphan_work_item)
        end
      end

      context 'with parent_wildcard_id NONE' do
        let(:params) { { work_item_parent_wildcard_id: 'none', project_id: project1.id } }

        it 'returns only work items without parents in the project' do
          # This should now only include work items from project1
          orphan_items_in_project = items.select { |item| item.project_id == project1.id }

          expect(orphan_items_in_project).to include(orphan_work_item)
          expect(orphan_items_in_project).not_to include(child_with_parent, another_child_with_parent)
        end
      end

      context 'when combining with other filters' do
        let_it_be(:confidential_orphan) { create(:work_item, confidential: true, project: project1) }
        let_it_be(:confidential_child) { create(:work_item, confidential: true, project: project1) }

        before do
          create(:parent_link, work_item_parent: parent_item, work_item: confidential_child)
        end

        context 'with NONE and confidential filter' do
          let(:params) { { work_item_parent_wildcard_id: 'none', confidential: true } }

          it 'returns only confidential work items without parents' do
            expect(items).to contain_exactly(confidential_orphan)
          end
        end
      end
    end

    context 'when using negated parent filters' do
      let(:scope) { 'all' }

      let_it_be(:parent1) { create(:work_item, :epic, project: project1) }
      let_it_be(:parent2) { create(:work_item, :epic, project: project1) }
      let_it_be(:parent3) { create(:work_item, :epic, project: project1) }

      let_it_be(:child_of_parent1) { create(:work_item, project: project1) }
      let_it_be(:child_of_parent2) { create(:work_item, project: project1) }
      let_it_be(:child_of_parent3) { create(:work_item, project: project1) }
      let_it_be(:orphan_item) { create(:work_item, project: project1) }

      before do
        create(:parent_link, work_item_parent: parent1, work_item: child_of_parent1)
        create(:parent_link, work_item_parent: parent2, work_item: child_of_parent2)
        create(:parent_link, work_item_parent: parent3, work_item: child_of_parent3)
      end

      context 'with negated parent_ids' do
        let(:params) { { not: { work_item_parent_ids: [parent1.id, parent2.id] } } }

        it 'returns work items not children of specified parents' do
          expect(items).to include(child_of_parent3, orphan_item)
          expect(items).not_to include(child_of_parent1, child_of_parent2)
        end
      end

      context 'with negated parent_ids including all parents' do
        let(:params) { { not: { work_item_parent_ids: [parent1.id, parent2.id, parent3.id] } } }

        it 'returns only orphan work items' do
          expect(items).to include(orphan_item)
          expect(items).not_to include(child_of_parent1, child_of_parent2, child_of_parent3)
        end
      end

      context 'with empty negated parent_ids' do
        let(:params) { { not: { work_item_parent_ids: [] } } }

        it 'returns all work items' do
          expect(items).to include(
            child_of_parent1, child_of_parent2, child_of_parent3, orphan_item
          )
        end
      end
    end
  end
end
