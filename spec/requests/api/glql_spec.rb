# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Glql, feature_category: :integrations do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group, name: 'test-group', developers: user) }
  let_it_be(:project) { create(:project, name: 'test-project', path: 'test-project', namespace: group) }
  let_it_be(:other_project) { create(:project, name: 'other-project', path: 'other-project', namespace: group) }

  let_it_be(:private_project) do
    create(:project, :private, name: 'private-project', path: 'private-project', namespace: group)
  end

  let_it_be(:opened_issue) do
    issue = create(:issue, :opened, project: project, title: 'Opened Issue', description: 'This is opened',
      created_at: 2.days.ago)
    create(:issue_assignee, assignee: user, issue: issue)

    issue
  end

  let_it_be(:closed_issue) do
    create(:issue, :closed, project: project, title: 'Closed Issue', description: 'This is closed',
      created_at: 1.day.ago)
  end

  let_it_be(:other_opened_issue) do
    create(:issue, :opened, project: other_project, title: 'Other Opened Issue',
      created_at: 3.days.ago)
  end

  let(:endpoint) { '/glql' }

  subject(:glql_request) { post api(endpoint, user), params: params }

  before do
    stub_licensed_features(ai_workflows: true)
  end

  describe 'POST /glql' do
    context 'for parameter validation' do
      let(:params) { {} }

      it 'returns 400 when glql_yaml parameter is missing' do
        glql_request

        expect(response).to have_gitlab_http_status(:bad_request)
        expect(json_response['error']).to include('glql_yaml is missing')
      end

      context 'when glql_yaml parameter exceeds limit' do
        let(:params) { { glql_yaml: 'a' * 10_001 } }

        it 'returns 400' do
          glql_request

          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['error']).to include('glql_yaml does not have a valid value')
        end
      end
    end

    context 'with valid requests' do
      let(:params) do
        {
          glql_yaml: <<~YAML
            query: group = "test-group" AND state = opened
          YAML
        }
      end

      it 'returns successful response with actual data', :aggregate_failures do
        glql_request

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['success']).to be(true)
        expect(json_response['data']).to be_a(Hash)
        expect(json_response['data']['nodes']).to be_an(Array)
      end

      it 'returns opened issues from accessible projects', :aggregate_failures do
        glql_request

        expect(response).to have_gitlab_http_status(:ok)

        issue_titles = get_issue_titles(json_response)
        expect(issue_titles).to include('Opened Issue', 'Other Opened Issue')
        expect(issue_titles).not_to include('Closed Issue')
      end

      context 'with frontmatter YAML configuration' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              ---
              fields: id,title,author
              group: test-group
              ---
              state = opened
            YAML
          }
        end

        it 'processes configuration and returns only specified fields', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response['success']).to be(true)
          expect(json_response['data']['nodes']).to be_an(Array)

          first_issue = get_first_issue(json_response)
          expect(first_issue).to have_key('id')
          expect(first_issue).to have_key('title')
          expect(first_issue).to have_key('author')
        end
      end

      context 'with limit configuration' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              limit: 1
              query: group = "test-group" AND state = opened
            YAML
          }
        end

        it 'applies the limit and returns only specified number of results', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response['success']).to be(true)
          expect(json_response['data']['nodes'].size).to eq 1
        end
      end

      context 'with project scope' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              query: project = "test-group/test-project" AND state = opened
            YAML
          }
        end

        it 'scopes query to specific project', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response['success']).to be(true)

          issue_titles = get_issue_titles(json_response)
          expect(issue_titles).to include('Opened Issue')
          expect(issue_titles).not_to include('Other Opened Issue')
        end
      end

      context 'with group scope' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              query: group = "test-group" AND state = opened
            YAML
          }
        end

        it 'scopes query to group and returns issues from all projects', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response['success']).to be(true)

          expect(get_issue_titles(json_response)).to include('Opened Issue', 'Other Opened Issue')
        end
      end

      context 'with sort configuration' do
        where(:params, :ordered_titles) do
          [
            [{
              glql_yaml: <<~YAML
                 fields: title
                 sort: created asc
                 query: group = "test-group" AND state = opened
              YAML
            }, ['Other Opened Issue', 'Opened Issue']],
            [{
              glql_yaml: <<~YAML
                 fields: title
                 sort: created desc
                 query: group = "test-group" AND state = opened
              YAML
            }, ['Opened Issue', 'Other Opened Issue']]
          ]
        end

        with_them do
          it 'applies sort order correctly', :aggregate_failures do
            glql_request

            expect(response).to have_gitlab_http_status(:ok)
            expect(json_response['success']).to be(true)

            expect(get_issue_titles(json_response)).to eq(ordered_titles)
          end
        end
      end

      context 'with closed state filter' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              query: group = "test-group" AND state = closed
            YAML
          }
        end

        it 'returns only closed issues', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:ok)

          issue_titles = get_issue_titles(json_response)
          expect(issue_titles).to include('Closed Issue')
          expect(issue_titles).not_to include('Opened Issue', 'Other Opened Issue')
        end
      end
    end

    context 'with error conditions' do
      context 'with invalid GLQL syntax' do
        let(:params) { { glql_yaml: 'invalid syntax @@@ ###' } }

        it 'returns bad request with error message', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['message']).to include('Error: Unexpected `syntax @@@ ###`')
        end
      end

      context 'with non-existent project' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              query: project = "test-group/non-existent" AND state = opened
            YAML
          }
        end

        it 'returns bad request for non-existent project', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['message']).to include('Error: Project does not exist or you do not have access to it')
        end
      end

      context 'with non-existent group' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              query: group = "non-existent" AND state = opened
            YAML
          }
        end

        it 'returns bad request for non-existent group', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['message']).to include('Error: Group does not exist or you do not have access to it')
        end
      end
    end

    context 'with authentication and authorization' do
      let(:params) do
        {
          glql_yaml: <<~YAML
            query: group = "test-group" AND state = opened
          YAML
        }
      end

      it 'allows access with AI workflows OAuth token', :aggregate_failures do
        oauth_token = create(:oauth_access_token, user: user, scopes: [:ai_workflows])

        post api(endpoint, oauth_access_token: oauth_token), params: params

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['success']).to be(true)
      end

      it 'denies access with limited OAuth token' do
        oauth_token = create(:oauth_access_token, user: user, scopes: [:read_user])

        post api(endpoint, oauth_access_token: oauth_token), params: params

        expect(response).to have_gitlab_http_status(:forbidden)
      end

      it 'allows access to public without authentication' do
        post api(endpoint), params: params

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['success']).to be(true)
      end

      context 'with private' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              query: project = "test-group/private-project" AND state = opened
            YAML
          }
        end

        it 'denies access without authentication', :aggregate_failures do
          post api(endpoint), params: params

          expect(response).to have_gitlab_http_status(:bad_request)
          expect(json_response['message']).to include('Error: Project does not exist or you do not have access to it')
        end
      end
    end

    context 'with rate limiting' do
      let(:params) do
        {
          glql_yaml: <<~YAML
            query: group = "test-group" AND state = opened
          YAML
        }
      end

      let(:query_sha) do
        Digest::SHA256.hexdigest(<<~YAML)
          query: group = "test-group" AND state = opened
        YAML
      end

      it 'returns 429 when rate limited', :aggregate_failures do
        allow(Gitlab::ApplicationRateLimiter).to receive(:peek).with(:glql, scope: query_sha).and_return(true)

        glql_request

        expect(response).to have_gitlab_http_status(:too_many_requests)
        expect(json_response['error']).to include('Query temporarily blocked')
      end
    end

    context 'with limit parameter processing' do
      before do
        # Create additional issues to test limits
        create_list(:issue, 5, :opened, project: project)
      end

      it 'uses default limit when not specified', :aggregate_failures do
        params = {
          glql_yaml: <<~YAML
            query: group = "test-group" AND state = opened
          YAML
        }

        post api(endpoint, user), params: params

        expect(response).to have_gitlab_http_status(:ok)
        # Should return all issues up to default limit (100)
        expect(json_response['data']['nodes'].size).to be <= 100
      end

      it 'applies specified limit', :aggregate_failures do
        params = {
          glql_yaml: <<~YAML
            limit: 3
            query: group = "test-group" AND state = opened
          YAML
        }

        post api(endpoint, user), params: params

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['data']['nodes'].size).to eq 3
      end

      it 'caps limit at maximum value of 100', :aggregate_failures do
        params = {
          glql_yaml: <<~YAML
            limit: 150
            query: group = "test-group" AND state = opened
          YAML
        }

        post api(endpoint, user), params: params

        expect(response).to have_gitlab_http_status(:ok)
        # Limit should be capped at 100
        expect(json_response['data']['nodes'].size).to be <= 100
      end
    end

    context 'with logging' do
      let(:params) do
        {
          glql_yaml: <<~YAML
            query: group = "test-group" AND state = opened
          YAML
        }
      end

      it 'executes without errors and logs execution', :aggregate_failures do
        expect(Gitlab::GraphqlLogger).to receive(:info).at_least(:once).and_call_original

        glql_request

        expect(response).to have_gitlab_http_status(:ok)
      end
    end

    context 'with variables from GLQL compilation' do
      before do
        # Create more issues than the limit
        create_list(:issue, 5, :opened, project: project)
      end

      let(:params) do
        {
          glql_yaml: <<~YAML
            fields: id,title,state,assignees
            query: group = "test-group" AND state = opened AND assignee = currentUser()
          YAML
        }
      end

      it 'returns the requested fields', :aggregate_failures do
        glql_request

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['success']).to be(true)

        first_issue = get_first_issue(json_response)
        expect(first_issue).to have_key('id')
        expect(first_issue).to have_key('title')
        expect(first_issue).to have_key('state')
        expect(first_issue['state']).to eq('OPEN')
        expect(first_issue['assignees']['nodes'].first['username']).to eq(user.username)
      end

      context 'with pagination variables' do
        let(:params) do
          {
            glql_yaml: <<~YAML
              limit: 2
              query: group = "test-group" AND state = opened
            YAML
          }
        end

        it 'returns pageInfo for pagination support', :aggregate_failures do
          glql_request

          expect(response).to have_gitlab_http_status(:ok)
          expect(json_response['data']['pageInfo']).to include(
            'hasNextPage' => true,
            'endCursor' => be_present
          )
          expect(json_response['data']['nodes'].size).to eq(2)
        end
      end
    end
  end

  private

  def get_first_issue(response)
    response['data']['nodes'].first
  end

  def get_issue_titles(response)
    response['data']['nodes'].pluck('title')
  end
end
