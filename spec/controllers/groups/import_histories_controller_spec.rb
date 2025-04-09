# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::ImportHistoriesController, feature_category: :importers do
  describe 'GET #show' do
    let_it_be(:owner) { create(:user) }
    let_it_be(:developer) { create(:user) }

    let_it_be(:group) { create(:group, :public) }
    let_it_be(:project) { create(:project, :public, namespace: group) }

    before_all do
      group.add_developer(developer)
      group.add_owner(owner)
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(import_history_visibility: false)
        sign_in(owner)
      end

      it 'returns a 404 error' do
        get :show, params: { group_id: group }

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end

    context 'when feature flag is enabled' do
      before do
        stub_feature_flags(import_history_visibility: true)
      end

      context 'when the user is the group owner' do
        before do
          sign_in(owner)
        end

        it 'renders the show template' do
          get :show, params: { group_id: group }

          expect(response).to render_template :show
        end
      end

      context 'when the user is not the group owner' do
        before do
          sign_in(developer)
        end

        it 'returns a 404 error' do
          get :show, params: { group_id: group }

          expect(response).to have_gitlab_http_status(:not_found)
        end
      end
    end
  end
end
