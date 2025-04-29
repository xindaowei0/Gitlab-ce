# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'RunnerAssignProject', feature_category: :runner do
  include GraphqlHelpers

  let_it_be(:group_owner) { create(:user) }

  let_it_be(:group) { create(:group, owners: group_owner) }

  let_it_be(:project) { create(:project, namespace: group, owners: group_owner) }

  let_it_be(:project2) { create(:project, namespace: group, owners: group_owner) }

  let_it_be(:runner) { create(:ci_runner, :project, projects: [project2]) }

  let(:mutation_params) do
    {
      id: project.to_global_id,
      runner_id: runner.to_global_id
    }
  end

  let(:mutation) do
    graphql_mutation(
      :runner_assign_project,
      mutation_params,
      <<-QL
      runner {
        ephemeralAuthenticationToken
        runnerType
        description
        maintenanceNote
        paused
        tagList
        accessLevel
        locked
        maximumTimeout
        runUntagged
      }
      QL
    )
  end

  let(:mutation_response) { graphql_mutation_response(:runner_assign_project) }

  it 'allows accessible to assign a project to a runner' do
    post_graphql_mutation(mutation, current_user: group_owner)
    expect(response).to have_gitlab_http_status(:success)
    expect(runner.reload.projects).to include(project)
  end
end
