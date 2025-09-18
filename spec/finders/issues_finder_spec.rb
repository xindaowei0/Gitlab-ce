# frozen_string_literal: true

require 'spec_helper'

RSpec.describe IssuesFinder, feature_category: :team_planning do
  include_context 'Issues or WorkItems Finder context', :issue

  it_behaves_like 'issues or work items finder', :issue, '{Issues|WorkItems}Finder#execute context'

  context 'when filtering by author username' do
    let_it_be(:issuable_parent) { create(:project) }
    let_it_be(:issuable_attributes) { { project: issuable_parent } }
    let_it_be(:issuable_factory) { :issue }
    let_it_be(:factory_params) { [] }

    let(:search_params) { { project_id: issuable_parent.id } }

    it_behaves_like 'filterable by group handle for', :author
    it_behaves_like 'filterable by group handle for', :assignees
  end

  context 'when filtering by group_id' do
    include_context '{Issues|WorkItems}Finder#execute context', :issue

    let(:params) { { group_id: group.id } }
    let(:scope) { 'all' }

    context 'when include_subgroup param not set' do
      it 'returns all group items' do
        expect(items).to contain_exactly(item1, item5)
      end

      context 'when projects outside the group are passed' do
        let(:params) { { group_id: group.id, projects: [project2.id] } }

        it 'returns no items' do
          expect(items).to be_empty
        end
      end

      context 'when projects of the group are passed' do
        let(:params) { { group_id: group.id, projects: [project1.id] } }

        it 'returns the item within the group and projects' do
          expect(items).to contain_exactly(item1, item5)
        end
      end

      context 'when projects of the group are passed as a subquery' do
        let(:params) { { group_id: group.id, projects: Project.id_in(project1.id) } }

        it 'returns the item within the group and projects' do
          expect(items).to contain_exactly(item1, item5)
        end
      end

      context 'when release_tag is passed as a parameter' do
        let(:params) { { group_id: group.id, release_tag: 'dne-release-tag' } }

        it 'ignores the release_tag parameter' do
          expect(items).to contain_exactly(item1, item5)
        end
      end
    end

    context 'when include_subgroup param is true' do
      before do
        params[:include_subgroups] = true
      end

      it 'returns all group and subgroup items' do
        expect(items).to contain_exactly(item1, item4, item5)
      end

      context 'when mixed projects are passed' do
        let(:params) { { group_id: group.id, projects: [project2.id, project3.id] } }

        it 'returns the item within the group and projects' do
          expect(items).to contain_exactly(item4)
        end
      end
    end
  end

  context 'when filtering by organization_id' do
    include_context '{Issues|WorkItems}Finder#execute context', :issue

    let_it_be(:organization1) { create(:organization) }
    let_it_be(:organization2) { create(:organization) }
    let_it_be(:org1_project1) { create(:project, organization: organization1) }
    let_it_be(:org1_project2) { create(:project, organization: organization1) }
    let_it_be(:org2_project1) { create(:project, organization: organization2) }
    let_it_be(:org1_issue1) { create(:issue, project: org1_project1) }
    let_it_be(:org1_issue2) { create(:issue, project: org1_project1) }
    let_it_be(:org1_issue3) { create(:issue, project: org1_project2) }
    let_it_be(:org2_issue1) { create(:issue, project: org2_project1) }

    let(:scope) { 'all' }

    before_all do
      org1_project1.add_maintainer(user)
      org1_project2.add_maintainer(user)
      org2_project1.add_maintainer(user)
    end

    context 'when filtering by organization1' do
      let(:params) { { organization_id: organization1.id } }

      it 'returns only issues from projects within organization1' do
        expect(items).to contain_exactly(org1_issue1, org1_issue2, org1_issue3)
      end
    end

    context 'when filtering by organization2' do
      let(:params) { { organization_id: organization2.id } }

      it 'returns only issues from projects within organization2' do
        expect(items).to contain_exactly(org2_issue1)
      end
    end

    context 'when organization_id is provided as an Organization object' do
      let(:params) { { organization_id: organization1 } }

      it 'returns only issues from projects within the organization' do
        expect(items).to contain_exactly(org1_issue1, org1_issue2, org1_issue3)
      end
    end

    context 'when organization_id is invalid' do
      let(:params) { { organization_id: non_existing_record_id } }

      it 'raises ActiveRecord::RecordNotFound' do
        expect { items }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'when combining organization_id with other filters' do
      let_it_be(:org1_labeled_issue) { create(:issue, project: org1_project1) }
      let_it_be(:org1_label) { create(:label, project: org1_project1) }
      let_it_be(:org1_label_link) { create(:label_link, label: org1_label, target: org1_labeled_issue) }

      let(:params) { { organization_id: organization1.id, label_name: org1_label.title } }

      it 'returns issues that match both organization and other filters' do
        expect(items).to contain_exactly(org1_labeled_issue)
      end
    end

    context 'when organization_id is combined with project_id' do
      let(:params) { { organization_id: organization1.id, project_id: org1_project1.id } }

      it 'returns issues from the specific project within the organization' do
        expect(items).to contain_exactly(org1_issue1, org1_issue2)
      end
    end

    context 'when organization_id is combined with group_id' do
      let_it_be(:org1_group) { create(:group, organization: organization1) }
      let_it_be(:org1_group_project) { create(:project, group: org1_group, organization: organization1) }
      let_it_be(:org1_group_issue) { create(:issue, project: org1_group_project) }

      let(:params) { { organization_id: organization1.id, group_id: org1_group.id } }

      before_all do
        org1_group_project.add_maintainer(user)
      end

      it 'returns issues from projects within both the organization and group' do
        expect(items).to contain_exactly(org1_group_issue)
      end
    end
  end

  context 'when filtering by a date' do
    let_it_be(:item_due_2_weeks_ago) { create(:issue, project: project1, due_date: 2.weeks.ago) }
    let_it_be(:item_due_yesterday) { create(:issue, project: project1, due_date: 1.day.ago) }
    let_it_be(:item_due_today) { create(:issue, project: project1, due_date: Date.current) }
    let_it_be(:item_due_tomorrow) { create(:issue, project: project1, due_date: 1.day.from_now) }
    let_it_be(:item_due_in_1_week) { create(:issue, project: project1, due_date: 1.week.from_now) }
    let(:scope) { 'all' }

    context 'when filtering by due_before' do
      include_context '{Issues|WorkItems}Finder#execute context', :issue

      let(:params) { { due_before: Date.current } }

      it 'returns relevant issues' do
        expect(items).to contain_exactly(item_due_2_weeks_ago, item_due_yesterday)
      end
    end

    context 'when filtering by due_after' do
      include_context '{Issues|WorkItems}Finder#execute context', :issue

      let(:params) { { due_after: Date.current } }

      it 'returns relevant issues' do
        expect(items).to contain_exactly(item_due_today, item_due_tomorrow, item_due_in_1_week)
      end
    end
  end
end
