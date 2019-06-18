# frozen_string_literal: true

require 'spec_helper'

describe Projects::DivergingCountsController do
  let(:project) { create(:project, :repository) }
  let(:repository) { project.repository }
  let(:user) { create(:user) }

  before do
    project.add_developer(user)
    controller.instance_variable_set(:@project, project)

    sign_in(user)
  end

  describe '#index' do
    before do
      refs = ['fix', 'add-pdf-file', 'branch-merged'].map do |branch_name|
        repository.find_branch(branch_name).dereferenced_target.sha
      end

      get :index,
          format: :json,
          params: {
            namespace_id: project.namespace,
            project_id: project,
            refs: refs
          }
    end

    it 'returns the commit counts behind and ahead of default branch' do
      parsed_response = JSON.parse(response.body)
      expect(parsed_response).to eq(
        "48f0be4bd10c1decee6fae52f9ae6d10f77b60f4" => {"behind"=>29, "ahead"=>2},
        "498214de67004b1da3d820901307bed2a68a8ef6" => {"behind"=>1, "ahead"=>0},
        "e774ebd33ca5de8e6ef1e633fd887bb52b9d0a7a" => {"behind"=>0, "ahead"=>3}
      )
    end
  end
end
