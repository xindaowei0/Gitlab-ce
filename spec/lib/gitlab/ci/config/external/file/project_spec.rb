# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::Ci::Config::External::File::Project do
  set(:project) { create(:project, :repository) }
  set(:user) { create(:user) }

  let(:context_user) { user }
  let(:context) { described_class::Context.new(nil, '12345', context_user) }
  let(:subject) { described_class.new(params, context) }

  before do
    project.add_developer(user)
  end

  describe '#matching?' do
    context 'when a file and project is specified' do
      let(:params) { { file: 'file.yml', project: 'project' } }

      it 'should return true' do
        expect(subject).to be_matching
      end
    end

    context 'with only file is specified' do
      let(:params) { { file: 'file.yml' } }

      it 'should return false' do
        expect(subject).not_to be_matching
      end
    end

    context 'with only project is specified' do
      let(:params) { { project: 'project' } }

      it 'should return false' do
        expect(subject).not_to be_matching
      end
    end

    context 'with a missing local key' do
      let(:params) { {} }

      it 'should return false' do
        expect(subject).not_to be_matching
      end
    end
  end

  describe '#valid?' do
    context 'when is a valid path is used' do
      let(:params) do
        { project: project.full_path, file: '/file.yml' }
      end

      before do
        stub_project_blob('HEAD', '/file.yml') { 'image: ruby:2.1' }
      end

      it 'should return true' do
        expect(subject).to be_valid
      end

      context 'when user does not have permission to access file' do
        let(:context_user) { create(:user) }

        it 'should return false' do
          expect(subject).not_to be_valid
          expect(subject.error_message).to include('Project `namespace1/project1` not found or access denied!')
        end
      end
    end

    context 'when is a valid path with custom ref is used' do
      let(:params) do
        { project: project.full_path, ref: 'v1.1.0', file: '/file.yml' }
      end

      before do
        stub_project_blob('v1.1.0', '/file.yml') { 'image: ruby:2.1' }
      end

      it 'should return true' do
        expect(subject).to be_valid
      end
    end

    context 'when non-existing file is requested' do
      let(:params) do
        { project: project.full_path, file: '/invalid-file.yml' }
      end

      it 'should return false' do
        expect(subject).not_to be_valid
        expect(subject.error_message).to include('File `/invalid-file.yml` for project `namespace1/project1` does not exist!')
      end
    end

    context 'when file is not a yaml file' do
      let(:params) do
        { project: project.full_path, file: '/invalid-file' }
      end

      it 'should return false' do
        expect(subject).not_to be_valid
        expect(subject.error_message).to include('Included file `/invalid-file` does not have YAML extension!')
      end
    end
  end

  private

  def stub_project_blob(ref, path)
    allow_any_instance_of(Repository)
      .to receive(:blob_data_at)
      .with(ref, path) { yield }
  end
end
