# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Ci::RunnerAdmissionControllers, feature_category: :continuous_integration do
  let_it_be(:path) { '/runner_admission_controllers' }
  let_it_be(:admin) { create(:admin) }
  let_it_be(:non_admin_user) { create(:user) }

  describe 'GET /runner_admission_controllers' do
    context 'when user is admin' do
      it 'returns a list of runner admission controllers' do
        create_list(:ci_runner_admission_controller, 3)

        get api(path, admin, admin_mode: true)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response.size).to eq(3)
      end
    end

    context 'when user is not admin' do
      let_it_be(:user) { create(:user) }

      it 'returns status 403 (forbidden)' do
        get api(path, non_admin_user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end
  end

  describe 'GET /runner_admission_controllers/:id' do
    context 'when user is admin' do
      it 'returns a single runner admission controller' do
        controller = create(:ci_runner_admission_controller)

        get api("#{path}/#{controller.id}", admin, admin_mode: true)

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['id']).to eq(controller.id)
      end
    end

    context 'when user is not admin' do
      let_it_be(:user) { create(:user) }

      it 'returns status 403 (forbidden)' do
        controller = create(:ci_runner_admission_controller)

        get api("#{path}/#{controller.id}", non_admin_user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end
  end

  describe 'POST /runner_admission_controllers' do
    context 'when user is admin' do
      it 'creates a new runner admission controller' do
        params = { description: 'New Controller' }

        post api(path, admin, admin_mode: true), params: params

        expect(response).to have_gitlab_http_status(:created)
        expect(json_response['description']).to eq('New Controller')
      end
    end

    context 'when user is not admin' do
      it 'returns status 403 (forbidden)' do
        params = { description: 'New Controller' }

        post api(path, non_admin_user), params: params

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end
  end

  describe 'DELETE /runner_admission_controllers/:id' do
    context 'when user is admin' do
      it 'deletes a runner admission controller' do
        controller = create(:ci_runner_admission_controller)

        delete api("#{path}/#{controller.id}", admin, admin_mode: true)

        expect(response).to have_gitlab_http_status(:no_content)
        expect(::Ci::RunnerAdmissionController.find_by_id(controller.id)).to be_nil
      end
    end

    context 'when user is not admin' do
      it 'returns status 403 (forbidden)' do
        controller = create(:ci_runner_admission_controller)

        delete api("#{path}/#{controller.id}", non_admin_user)

        expect(response).to have_gitlab_http_status(:forbidden)
      end
    end
  end
end
