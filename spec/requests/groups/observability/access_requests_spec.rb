# frozen_string_literal: true

require 'spec_helper'

RSpec.describe "Groups::Observability::AccessRequests", feature_category: :observability do
  let_it_be(:group) { create(:group, :public) }
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :empty_repo, group: group) }

  let(:valid_params) do
    {
      access_request: {
        reason: 'Need access for monitoring production services',
        intended_use: 'Monitor application metrics and logs',
        expected_duration: '1-3 months',
        additional_info: 'Working on performance optimization project'
      }
    }
  end

  let(:service_instance) { instance_double(::Observability::AccessRequestService) }

  before_all do
    group.add_developer(user)
    automation_bot = Users::Internal.automation_bot
    project.add_developer(automation_bot)
  end

  before do
    sign_in(user)
    allow(::Observability::AccessRequestService).to receive(:new).and_return(service_instance)
  end

  shared_context 'with feature flag enabled' do
    before do
      stub_feature_flags(observability_sass_features: group)
    end
  end

  shared_context 'with feature flag disabled' do
    before do
      stub_feature_flags(observability_sass_features: false)
    end
  end

  shared_context 'without permissions' do
    before do
      group.members.find_by(user: user).destroy!
    end
  end

  describe "GET /new" do
    subject(:get_new_access_request) { get new_group_observability_access_requests_path(group) }

    context 'when feature flag is enabled' do
      include_context 'with feature flag enabled'

      it "returns http success and renders new template" do
        get_new_access_request
        expect(response).to have_gitlab_http_status(:success)
        expect(response).to render_template(:new)
      end

      context 'without proper permissions' do
        include_context 'without permissions'

        it 'returns 403' do
          get_new_access_request
          expect(response).to have_gitlab_http_status(:forbidden)
        end
      end
    end

    context 'when feature flag is disabled' do
      include_context 'with feature flag disabled'

      it 'returns 404' do
        get_new_access_request
        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end

  describe "POST /create" do
    subject(:create_access_request) { post group_observability_access_requests_path(group), params: valid_params }

    context 'when feature flag is enabled' do
      include_context 'with feature flag enabled'

      context 'with proper permissions' do
        context 'when service succeeds' do
          before do
            allow(service_instance).to receive(:execute)
            .and_return(ServiceResponse.success(payload: { issue: create(:issue) }))
          end

          it 'returns http success and calls service correctly' do
            create_access_request
            expect(response).to have_gitlab_http_status(:success)
            expect(::Observability::AccessRequestService).to have_received(:new).with(group, user)
            expect(service_instance).to have_received(:execute)
          end
        end

        context 'when service fails' do
          let(:error_message) { 'You are not authorized to request observability access' }

          before do
            allow(service_instance).to receive(:execute).and_return(ServiceResponse.error(message: error_message))
          end

          it 'returns unprocessable entity and sets flash message' do
            create_access_request
            expect(response).to have_gitlab_http_status(:unprocessable_entity)
            expect(flash.now[:alert]).to eq(error_message)
            expect(response).to render_template(:new)
          end
        end
      end

      context 'without proper permissions' do
        include_context 'without permissions'

        it 'returns 403 without calling service' do
          create_access_request
          expect(::Observability::AccessRequestService).not_to have_received(:new)
          expect(response).to have_gitlab_http_status(:forbidden)
        end
      end
    end

    context 'when feature flag is disabled' do
      include_context 'with feature flag disabled'

      it 'returns 404 without calling service' do
        create_access_request
        expect(::Observability::AccessRequestService).not_to have_received(:new)
        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end
end
