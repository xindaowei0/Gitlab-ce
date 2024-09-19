# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Get data for the client', feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:current_user) { create(:user, developer_of: group) }

  let(:params) { {} }

  let(:query) do
    <<~QUERY
      query($fullPath: ID) {
        clientProvider(fullPath: $fullPath) {
          isSignedIn

          paths {
            autocompleteAwardEmojisPath
            epicsListPath
            labelsFetchPath
            groupIssuesPath
            reportAbusePath
            newCommentTemplatePaths
            signInPath
            issuesListPath
            labelsManagePath
            registerPath
            groupPath
          }

          permissions {
            showNewIssueLink
            canBulkEditEpics
            canAdminLabel
            canCreateEpic
          }

          features {
            epicWorkItemsEnabled
            hasIssueWeightsFeature
            hasOkrsFeature
            hasEpicsFeature
            hasIterationsFeature
            hasIssuableHealthStatusFeature
            hasScopedLabelsFeature
            hasQualityManagementFeature
            hasSubepicsFeature
          }
        }
      }
    QUERY
  end

  subject(:execute_query) do
    post_graphql(query, current_user: current_user, variables: { fullPath: project.full_path })
  end

  shared_examples 'responds to all fields' do
    it 'successfully responds to all fields', :aggregate_failures do
      execute_query

      expected_fields.each do |field|
        key = field.to_s.camelize(:lower)

        expect(data_fields).to have_key(key), "#{key} is missing"
      end
    end
  end

  describe 'root fields' do
    let(:expected_fields) { [:is_signed_in] }
    let(:data_fields) { graphql_data['clientProvider'] }

    it_behaves_like 'responds to all fields'
  end

  describe 'permissions' do
    let(:expected_fields) { ::WorkItems::PermissionProvider.public_fields.keys }
    let(:data_fields) { graphql_data['clientProvider']['permissions'] }

    it_behaves_like 'responds to all fields'
  end

  describe 'paths' do
    let(:expected_fields) { ::WorkItems::PathProvider.public_fields.keys }
    let(:data_fields) { graphql_data['clientProvider']['paths'] }

    it_behaves_like 'responds to all fields'
  end

  describe 'features' do
    let(:expected_fields) { ::WorkItems::FeatureProvider.public_fields.keys }
    let(:data_fields) { graphql_data['clientProvider']['features'] }

    it_behaves_like 'responds to all fields'

    it 'sets features correctly' do
      execute_query

      expect(data_fields['epicWorkItemsEnabled']).to eq(group.work_item_epics_enabled?(current_user))
    end
  end
end
