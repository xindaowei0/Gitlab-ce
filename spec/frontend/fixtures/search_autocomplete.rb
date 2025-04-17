# frozen_string_literal: true

require 'spec_helper'

RSpec.describe SearchController, 'search autocomplete (JavaScript fixtures)', type: :controller, feature_category: :global_search do
  include JavaScriptFixturesHelpers

  let_it_be(:user) { create(:user, namespace: group) }
  let_it_be(:user2) { create(:user, username: 'mock_user_a', namespace: group) }
  let_it_be(:user3) { create(:user, username: 'mock_user_b', namespace: group) }
  let_it_be(:user4) { create(:user, username: 'mock_user_c', namespace: group) }
  let_it_be(:user5) { create(:user, username: 'mock_user_d', namespace: group) }

  let_it_be(:group) { create(:group, name: 'MockGroup1', path: 'mockgroup1') }
  let_it_be(:project1) { create(:project, namespace: group, name: 'MockProject1', path: 'mockproject1') }
  let_it_be(:project2) { create(:project, namespace: group, name: 'MockProject2', path: 'mockproject2') }

  let_it_be(:owner) { group.add_owner(user).user }
  let_it_be(:maintainer) { group.add_maintainer(user2).user }
  let_it_be(:developer) { group.add_developer(user3).user }
  let_it_be(:guest) { group.add_guest(user4).user }
  let_it_be(:developer2) { group.add_developer(user5).user }

  before do
    sign_in(user)
  end

  it 'search_autocomplete/autocomplete.json' do
    # Create 4 users with specific names to match your example

    # Make the actual API call with the search term 'mock'
    # This should find our mock projects and group
    get :autocomplete, params: { term: 'mock', filter: 'search' }, format: :json

    expect(response).to have_gitlab_http_status(:ok)

    first_response = Gitlab::Json.parse(response.body)

    get :autocomplete, params: { term: 'help', filter: 'generic' }, format: :json

    help_results = Gitlab::Json.parse(response.body)

    combined_results = first_response + help_results

    response.body = combined_results.to_json

    store_frontend_fixture(response, 'search_autocomplete/autocomplete.json')
  end
end
