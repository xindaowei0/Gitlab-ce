# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::CommitDiffsStreamController, feature_category: :source_code_management do
  let_it_be(:project)  { create(:project, :repository) }
  let_it_be(:user)     { create(:user) }
  let(:commit) { project.commit("master") }

  before do
    sign_in(user)
  end

  describe 'GET diffs' do
    def go
      params = {
        namespace_id: project.namespace,
        project_id: project,
        id: commit.id
      }

      get :diffs, params: params
    end

    it 'streams the response' do
      go

      expect(response).to be_a_kind_of(ActionController::Live::Response)
    end
  end
end
