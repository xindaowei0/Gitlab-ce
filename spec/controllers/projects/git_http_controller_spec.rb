require 'spec_helper'

describe Projects::GitHttpController do
  let(:project) { create(:project, :public, :repository) }

  describe 'HEAD #info_refs' do
    it 'returns 403' do
      head :info_refs, params: { namespace_id: project.namespace.to_param, project_id: project.path + '.git' }

      expect(response.status).to eq(403)
    end
  end
end
