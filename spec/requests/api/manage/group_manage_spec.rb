# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Manage::GroupManage, feature_category: :system_access do
  let(:group) { create(:group) }
  let(:user) { create(:enterprise_user, enterprise_group: group) }
  let(:token) { create(:personal_access_token, user: user, scopes: [:api]) }

  before do
    group.add_owner(user)
  end

  shared_examples 'response as expected' do
    subject { get api(path, personal_access_token: token) }

    it "status, count and result as expected" do
      subject

      case status
      when :bad_request
        expect(json_response).to eq(result)
      when :ok
        expect(map_id(json_response)).to a_collection_containing_exactly(*result)
      end

      expect(response).to have_gitlab_http_status(status)
      expect(json_response.count).to eq(result_count)
    end
  end

  describe 'GET /groups/:id/manage/personal_access_tokens' do
    let_it_be(:path) { "/groups/#{group.id}/manage/personal_access_tokens" }

    it 'returns personal access tokens for the group' do
      get api(path, personal_access_token: token)

      expect(response).to have_gitlab_http_status(:ok)
      expect_paginated_array_response([token.id])
      expect(json_response).to be_an_instance_of(Array)
      expect(json_response.first).to include('id', 'name', 'scopes', 'expires_at')
    end

    it 'returns 404 for non-existing group' do
      get api("/groups/non-existing/manage/personal_access_tokens", personal_access_token: token)

      expect(response).to have_gitlab_http_status(:not_found)
    end

    it 'returns 403 for unauthorized user' do
      unauthorized_user = create(:user)
      token = create(:personal_access_token, user: unauthorized_user, scopes: [:api])

      get api(path, personal_access_token: token)

      expect(response).to have_gitlab_http_status(:forbidden)
    end

    # context 'filter with active parameter' do
    #   let_it_be(:inactive_token1) { create(:personal_access_token, user: user, revoked: true) }
    #   let_it_be(:inactive_token2) { create(:personal_access_token, user: user,
    # expires_at: Time.new(2022, 01, 01, 00, 00, 00)) }
    #   let_it_be(:active_token) { create(:personal_access_token, user: user) }

    #   where(:state, :status, :result_count, :result) do
    #     'inactive' | :ok          | 2 | lazy { [inactive_token1.id, inactive_token2.id] }
    #     'active'   | :ok          | 2 | lazy { [active_token.id, current_users_token.id] }
    #     'asdf'     | :bad_request | 1 | { "error" => "state does not have a valid value" }
    #   end

    #   with_them do
    #     it_behaves_like 'response as expected', state: params[:state]
    #   end
    # end
  end
end
