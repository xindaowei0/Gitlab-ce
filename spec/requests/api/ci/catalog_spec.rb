# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Ci::Catalog, feature_category: :pipeline_composition do
  include HttpBasicAuthHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :public, :catalog_resource_with_components) }
  let_it_be(:catalog_resource) { create(:ci_catalog_resource, project: project) }
  let_it_be(:release) do
    create(:release, project: project, sha: project.repository.root_ref_sha, author: user)
  end

  let(:metadata) do
    [
      { name: 'hello-component', spec: { inputs: { hello: nil } } },
      { name: 'world-component', spec: { inputs: { world: { default: 'abc' } } } }
    ]
  end

  describe 'POST /projects/:id/catalog/publish' do
    let(:url) { "/projects/#{project.id}/catalog/publish" }

    subject(:publish) do
      post api(url, user), params: { version: release.tag, metadata: metadata }
    end

    context 'when the project does not exist' do
      let(:url) { "/projects/invalid-path/catalog/publish" }

      it 'returns a 404 response' do
        publish

        expect(response).to have_gitlab_http_status(:not_found)
        expect(json_response['message']).to eq('404 Project Not Found')
      end
    end

    context 'when the user is not authorized to project' do
      it 'returns a 403 response' do
        publish

        expect(response).to have_gitlab_http_status(:forbidden)
        expect(json_response['message']).to eq('403 Forbidden')
      end
    end

    context 'when the user is not authorized to update the release' do
      before_all do
        project.add_guest(user)
      end

      it 'returns a 403 response' do
        publish

        expect(response).to have_gitlab_http_status(:forbidden)
        expect(json_response['message']).to eq('403 Forbidden')
      end
    end

    context 'when the user is authorized as developer' do
      before_all do
        project.add_developer(user)
      end

      it 'returns a success response' do
        publish

        expect(response).to have_gitlab_http_status(:created)
        expect(json_response['name']).to eq(release.tag)
        expect(json_response['components']).to match_array(
          [
            { 'name' => 'hello-component', 'spec' => { 'inputs' => { 'hello' => nil } } },
            { 'name' => 'world-component', 'spec' => { 'inputs' => { 'world' => { 'default' => 'abc' } } } }
          ]
        )
      end

      context 'when the release author is different' do
        let(:release) { create(:release, project: project, sha: project.repository.root_ref_sha) }

        it 'returns a 403 response' do
          publish

          expect(response).to have_gitlab_http_status(:unprocessable_entity)
          expect(json_response['message']).to eq('Published by must be the same as the release author')
        end
      end

      context 'when the release does not exist' do
        let(:release) { create(:release) }

        it 'returns a 404 response' do
          publish

          expect(response).to have_gitlab_http_status(:not_found)
          expect(json_response['message']).to eq('404 Not found')
        end
      end
    end
  end
end
