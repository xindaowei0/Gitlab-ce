# frozen_string_literal: true

require 'spec_helper'

describe Projects::Tags::ReleasesController do
  let!(:project) { create(:project, :repository) }
  let!(:user)    { create(:user) }
  let!(:release) { create(:release, project: project) }
  let!(:tag)     { release.tag }

  before do
    project.add_developer(user)
    sign_in(user)
  end

  describe 'GET #edit' do
    it 'initializes a new release' do
      tag_id = release.tag
      project.releases.destroy_all # rubocop: disable DestroyAll

      get :edit, params: { namespace_id: project.namespace, project_id: project, tag_id: tag_id }

      release = assigns(:release)
      expect(release).not_to be_nil
      expect(release).not_to be_persisted
    end

    it 'retrieves an existing release' do
      get :edit, params: { namespace_id: project.namespace, project_id: project, tag_id: release.tag }

      release = assigns(:release)
      expect(release).not_to be_nil
      expect(release).to be_persisted
    end
  end

  describe 'PUT #update' do
    it 'updates release note description' do
      update_release('description updated')

      release = project.releases.find_by_tag(tag)
      expect(release.description).to eq("description updated")
    end

    it 'deletes release note when description is null' do
      expect { update_release('') }.to change(project.releases, :count).by(-1)
    end

    it 'creates a release if one does not exist' do
      tag_without_release = project.repository.tags.reject do |tag|
        tag.name == release.tag
      end.first

      expect(project.releases.count).to eq(1)

      put :update, params: {
        namespace_id: project.namespace.to_param,
        project_id: project,
        tag_id: tag_without_release.name,
        release: { description: "a new release" }
      }

      expect(project.releases.count).to eq(2)
    end

    it 'sets the release name, sha, and author for a new release' do
      tag_without_release = project.repository.tags.reject do |tag|
        tag.name == release.tag
      end.first

      put :update, params: {
        namespace_id: project.namespace.to_param,
        project_id: project,
        tag_id: tag_without_release.name,
        release: { description: "a new release" }
      }

      release = project.releases.find_by(description: "a new release")

      expect(release.name).to eq(tag_without_release.name)
      expect(release.sha).to eq(tag_without_release.target_commit.sha)
      expect(release.author.id).to eq(user.id)
    end
  end

  def update_release(description)
    put :update, params: {
      namespace_id: project.namespace.to_param,
      project_id: project,
      tag_id: release.tag,
      release: { description: description }
    }
  end
end
