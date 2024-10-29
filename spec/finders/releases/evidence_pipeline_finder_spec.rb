# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Releases::EvidencePipelineFinder, '#execute', feature_category: :release_evidence do
  let(:params) { {} }
  let(:project) { create(:project, :repository) }
  let(:tag_name) { project.repository.tag_names.first }
  let(:sha) { project.repository.find_tag(tag_name).dereferenced_target.sha }
  let!(:pipeline) { create(:ci_empty_pipeline, sha: sha, project: project) }

  subject { described_class.new(project, params).execute }

  context 'when the tag is passed' do
    let(:params) { { tag: tag_name } }

    it 'returns the evidence pipeline' do
      expect(subject).to eq(pipeline)
    end
  end

  context 'when the ref is passed' do
    let(:params) { { ref: sha } }

    it 'returns the evidence pipeline' do
      expect(subject).to eq(pipeline)
    end
  end

  context 'empty params' do
    it 'returns nil' do
      expect(subject).to be_nil
    end
  end

  # TODO: remove this with the release creation moved to it's own form https://gitlab.com/gitlab-org/gitlab/-/issues/214245
  context 'params[:evidence_pipeline] is present' do
    let(:params) { { evidence_pipeline: pipeline } }

    it 'returns the passed evidence pipeline' do
      expect(subject).to eq(pipeline)
    end
  end

  context 'with caching attributes' do
    let(:params) { { tag: tag_name } }
    let(:cache_key) { "project:#{project.id}:latest_ci_pipeline:#{sha}" }
    let(:repository) { project.repository }
    let(:mock_tag) { repository.find_tag(tag_name) }

    it 'caches the pipeline lookup' do
      expect(Rails.cache).to receive(:fetch).with(cache_key, { expires_in: 1.hour }).and_call_original

      expect(subject).to eq(pipeline)
    end

    it 'memoizes sha and tag lookup' do
      expect(repository).to receive(:find_tag).once.and_return(mock_tag)
      expect(mock_tag).to receive(:dereferenced_target).once.and_call_original

      3.times { subject }
    end

    context 'with ref instead of tag' do
      let(:params) { { ref: sha } }

      it 'memoizes sha with commit instead of target' do
        expect(repository).to receive(:commit).once.and_call_original

        3.times { subject }
      end
    end
  end
end
