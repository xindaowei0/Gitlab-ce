# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Query.project.workItemTypes.widgetsLostOnConversion', feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:current_user) { create(:user, developer_of: group) }

  let_it_be(:source_type) { create(:work_item_type, :non_default) }
  let_it_be(:target_type) { create(:work_item_type, :non_default) }

  let_it_be(:shared_widget1) do
    create(:widget_definition, work_item_type: source_type, widget_type: 'description', name: 'Description')
  end

  let_it_be(:shared_widget2) do
    create(:widget_definition, work_item_type: target_type, widget_type: 'description', name: 'Description')
  end

  let_it_be(:source_only_widget1) do
    create(:widget_definition, work_item_type: source_type, widget_type: 'labels', name: 'Labels')
  end

  let_it_be(:source_only_widget2) do
    create(:widget_definition, work_item_type: source_type, widget_type: 'assignees', name: 'Assignees')
  end

  let_it_be(:target_only_widget) do
    create(:widget_definition, work_item_type: target_type, widget_type: 'milestone', name: 'Milestone')
  end

  let(:query) do
    <<~QUERY
      query {
        project(fullPath: "#{project.full_path}") {
          workItemTypes {
            nodes {
              id
              name
              widgetsLostOnConversion(
                source: "#{source_type.to_gid}"
                target: "#{target_type.to_gid}"
              ) {
                type
              }
            }
          }
        }
      }
    QUERY
  end

  before do
    post_graphql(query, current_user: current_user)
  end

  it_behaves_like 'a working graphql query'

  it 'returns widgets lost on conversion for work item types' do
    work_item_types = graphql_data.dig('project', 'workItemTypes', 'nodes')

    expect(work_item_types).to be_present

    work_item_types.each do |type|
      widgets_lost = type['widgetsLostOnConversion']
      expect(widgets_lost).to be_an(Array)

      expect(widgets_lost.size).to eq(2)

      widget_types = widgets_lost.pluck('type')
      expect(widget_types).to contain_exactly('LABELS', 'ASSIGNEES')

      expect(widgets_lost).to all(have_key('type'))
    end
  end

  context 'when user does not have permission' do
    let(:current_user) { create(:user) }

    it 'returns null for project' do
      expect(graphql_data['project']).to be_nil
    end
  end

  context 'with invalid source work item type' do
    let(:query) do
      <<~QUERY
        query {
          project(fullPath: "#{project.full_path}") {
            workItemTypes {
              nodes {
                id
                name
                widgetsLostOnConversion(
                  source: "gid://gitlab/WorkItems::Type/999999"
                  target: "#{target_type.to_gid}"
                ) {
                  type
                }
              }
            }
          }
        }
      QUERY
    end

    it 'returns empty array for widgets lost on conversion' do
      work_item_types = graphql_data.dig('project', 'workItemTypes', 'nodes')

      expect(work_item_types).to be_present
      work_item_types.each do |type|
        expect(type['widgetsLostOnConversion']).to be_empty
      end
    end
  end

  context 'with invalid target work item type' do
    let(:query) do
      <<~QUERY
        query {
          project(fullPath: "#{project.full_path}") {
            workItemTypes {
              nodes {
                id
                name
                widgetsLostOnConversion(
                  source: "#{source_type.to_gid}"
                  target: "gid://gitlab/WorkItems::Type/999999"
                ) {
                  type
                }
              }
            }
          }
        }
      QUERY
    end

    it 'returns empty array for widgets lost on conversion' do
      work_item_types = graphql_data.dig('project', 'workItemTypes', 'nodes')

      work_item_types.each do |type|
        expect(type['widgetsLostOnConversion']).to be_empty
      end
    end
  end
end
