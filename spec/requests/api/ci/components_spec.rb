# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Ci::Components, feature_category: :pipeline_composition, urgency: :low do
  let_it_be(:project) do
    project = create(
      :project, :custom_repo, :public,
      files: {
        'templates/secret-detection.yml' => 'image: alpine_1',
        'templates/dast/template.yml' => 'image: alpine_2'
      }
    )
    create(:ci_catalog_resource, project: project)

    project.repository.add_tag(project.creator, '1.1.0', project.repository.commit.sha)
    create(:release, :with_catalog_resource_version, project: project, tag: 'v0.1', sha: project.repository.commit.sha)

    project
  end

  describe 'GET :id/components/:path' do
    subject(:get_component) do
      get api("/projects/#{CGI.escape(project.full_path)}/components/#{component_path}"), params: { version: version }
    end

    context 'when the component exists' do
      let(:component_path) { 'secret-detection' }
      let(:version) { '1.1.0' }

      it 'returns the component' do
        get_component

        expect(response).to have_gitlab_http_status(:ok)
        expect(json_response['content']).to eq('image: alpine_1')
        expect(json_response['path']).to eq('templates/secret-detection.yml')
      end
    end
  end
end
