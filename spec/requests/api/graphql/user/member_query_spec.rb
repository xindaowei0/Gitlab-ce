# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Member', feature_category: :groups_and_projects do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:group_member) { create(:group_member, :developer, source: group) }
  let_it_be(:project_member) { create(:project_member, :developer, source: project) }

  let_it_be(:fields) do
    <<~HEREDOC
      nodes {
        fullName
        webUrl
        expiresAt
        lastActivityOn
        accessLevel {
          integerValue
          stringValue
        }
      }
    HEREDOC
  end

  let_it_be(:query) do
    graphql_query_for('users', {
      usernames: [
        group_member.user.username,
        project_member.user.username
      ]
    }, query_graphql_field("memberships", {}, fields))
  end

  before do
    group.add_member(current_user, :owner)
    post_graphql(query, current_user: current_user)
  end

  it_behaves_like 'a working graphql query'
end
