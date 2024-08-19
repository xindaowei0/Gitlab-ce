# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Editing of a machine learning model version', feature_category: :mlops do
  include GraphqlHelpers
  let_it_be(:model_version) { create(:ml_model_versions, :with_package, description: 'A **description**') }
  let_it_be(:project) { model_version.project }
  let_it_be(:current_user) { project.owner }
  let_it_be(:guest) { create(:user) }

  let(:version) { model_version.version }
  let(:description) { 'A description' }

  let(:new_description) { 'A **new** description' }
  let(:edit_input) do
    { project_path: project.full_path, description: new_description, model_id: model_version.model.to_gid,
      version: version }
  end

  let(:mutation) { graphql_mutation(:ml_model_version_edit, edit_input, nil, ['version']) }
  let(:mutation_response) { graphql_mutation_response(:ml_model_version_edit) }

  context 'when user is not allowed write changes' do
    before do
      allow(Ability).to receive(:allowed?).and_call_original
      allow(Ability).to receive(:allowed?)
                          .with(current_user, :write_model_registry, project)
                          .and_return(false)
    end

    it_behaves_like 'a mutation that returns a top-level access error'
  end

  context 'when the user is not part of the project' do
    it 'returns an error' do
      post_graphql_mutation(mutation, current_user: guest)
      expect { mutation }.to not_change { ::Ml::Model.count }
      expect(mutation_response).to be_nil
    end
  end

  context 'when the user is authenticated' do
    before do
      edit_input
    end

    context 'when the model does not exist' do
      it 'returns an error' do
        expect(edit_input[:model_id]).to eq(model_version.model.to_gid)
        edit_input[:model_id] = "gid://gitlab/Ml::Model/0"

        post_graphql_mutation(mutation, current_user: current_user)

        expect(mutation_response['errors']).not_to be_empty
        expect(mutation_response['errors']).to match_array(['Model not found'])
      end
    end

    context 'when the model exists' do
      it 'updates the model description' do
        expect(edit_input[:model_id]).to eq(model_version.model.to_gid)
        post_graphql_mutation(mutation, current_user: current_user)

        expect(mutation_response['errors']).to be_empty

        model_version.reload
        expect(model_version.description).to eq(new_description)
      end
    end

    context 'when the model is not part of the project' do
      before do
        edit_input[:project_path] = create(:project).full_path
        post_graphql_mutation(mutation, current_user: current_user)
      end

      it_behaves_like 'a mutation that returns a top-level access error'
    end
  end
end
