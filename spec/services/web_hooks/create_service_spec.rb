# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WebHooks::CreateService, feature_category: :webhooks do
  let_it_be(:current_user) { create(:user) }

  describe '#execute' do
    let_it_be(:project) { create(:project) }
    let_it_be(:hook_params) { { url: 'https://example.com/hook', project_id: project.id } }
    let_it_be(:relation) { ProjectHook.none }

    subject(:webhook_created) { described_class.new(current_user) }

    it 'creates a new hook' do
      expect do
        response = webhook_created.execute(hook_params, relation)

        expect(response).to be_success
        expect(response[:async]).to eq(false)
      end.to change { ProjectHook.count }.by(1)
    end

    it 'returns an error response if the hook is invalid' do
      hook_params[:project_id] = nil

      response = webhook_created.execute(hook_params, relation)

      expect(response).not_to be_success
      expect(response[:message]).to eq("Project can't be blank")
      expect(response[:http_status]).to eq(422)
    end
  end
end
