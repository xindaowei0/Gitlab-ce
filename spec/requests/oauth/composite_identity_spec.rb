# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Composite Identity', feature_category: :system_access do
  include ApiHelpers

  let_it_be(:group) { create(:group, :private) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:service_account) { create(:service_account, provisioned_by_group: group, username: 'duo') }
  let_it_be(:user) { create(:user) }
  let(:oauth_access_token) { create(:oauth_access_token, user: service_account, scopes: [:api, :"user:#{user.id}"]) }

  subject(:create_issue) do
    post api("/projects/#{project.id}/issues", oauth_access_token: oauth_access_token), params: { title: 'new issue' }
  end

  context 'when service account is a member' do
    before_all do
      project.add_developer(service_account)
    end

    context 'when delegating user is a member' do
      before_all do
        project.add_developer(user)
      end

      it 'action is successful' do
        create_issue

        expect(response).to have_gitlab_http_status(:created)
      end
    end

    context 'when delegating user is not a member' do
      it 'is does not allow access' do
        create_issue

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end

    context 'when delegating user id is missing from OAuth access' do
      let(:oauth_token) { create(:oauth_access_token, user: service_account, scopes: [:api]) }

      it 'is does not allow access' do
        create_issue

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end

  context 'when service account is not a member' do
    it 'is does not allow access' do
      create_issue

      expect(response).to have_gitlab_http_status(:not_found)
    end
  end
end
