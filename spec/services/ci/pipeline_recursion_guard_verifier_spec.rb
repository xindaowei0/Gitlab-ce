# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::PipelineRecursionGuardVerifier, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
  let_it_be(:ci_build) { create(:ci_build, pipeline: pipeline, project: project) }

  let(:build_id) { ci_build.id }
  let(:new_sha) { '123456789abcdef' }
  let(:old_sha) { 'abcdef123456789' }
  let(:changes) { "#{old_sha} #{new_sha} refs/heads/master\n" }
  let(:redis) { Gitlab::Redis::SharedState.with { |redis| redis } }
  let(:max_chain_depth) { described_class::MAX_CHAIN_DEPTH }
  let(:key_prefix) { described_class::KEY_PREFIX }
  let(:key_expiry) { described_class::KEY_EXPIRY }

  let(:params) do
    {
      'gitaly_context' => { 'glBuildId' => build_id },
      'changes' => changes
    }
  end

  subject(:verifier) { described_class.new(params) }

  # Helper methods
  def redis_key(sha)
    "#{key_prefix}:{#{sha}}"
  end

  def set_chain_depth(sha, depth)
    redis.set(redis_key(sha), depth.to_s, ex: key_expiry)
  end

  def get_chain_depth(sha)
    depth = redis.get(redis_key(sha))
    depth&.to_i
  end

  before do
    # Clean Redis before each test
    redis.scan_each(match: "#{key_prefix}:*") do |key|
      redis.del(key)
    end
  end

  after do
    # Clean Redis after each test
    redis.scan_each(match: "#{key_prefix}:*") do |key|
      redis.del(key)
    end
  end

  describe '#execute' do
    context 'with invalid parameters' do
      context 'when build ID is not provided' do
        let(:params) do
          { 'changes' => changes }
        end

        it 'returns an error' do
          response = verifier.execute

          expect(response).to be_error
          expect(response.message).to eq('No Build ID provided')
        end
      end

      context 'when build ID does not exist' do
        let(:build_id) { non_existing_record_id }

        it 'returns an error' do
          response = verifier.execute

          expect(response).to be_error
          expect(response.message).to eq('Build ID not found')
        end
      end
    end

    context 'with scheduled pipelines' do
      let_it_be(:scheduled_pipeline) { create(:ci_pipeline, source: 'schedule', project: project) }
      let_it_be(:scheduled_build) { create(:ci_build, pipeline: scheduled_pipeline, project: project) }
      let(:build_id) { scheduled_build.id }

      it 'skips recursion check and returns success' do
        expect(verifier).not_to receive(:get_chain_depth)

        response = verifier.execute

        expect(response).to be_success
      end
    end

    context 'with a successful pipeline chain verification' do
      context 'with a new chain (no previous chain)' do
        it 'records a new chain with depth 1' do
          response = verifier.execute

          expect(response).to be_success
          expect(get_chain_depth(new_sha)).to eq(1)
        end
      end

      context 'with an existing chain' do
        before do
          set_chain_depth(old_sha, 2)
        end

        it 'increments the depth based on the previous chain' do
          response = verifier.execute

          expect(response).to be_success
          expect(get_chain_depth(new_sha)).to eq(3)
        end
      end

      context 'with multiple changes' do
        let(:middle_sha) { 'def789abc456123' }
        let(:changes) { "#{old_sha} #{middle_sha} refs/heads/master\n#{middle_sha} #{new_sha} refs/heads/master\n" }

        it 'processes each change incrementally' do
          response = verifier.execute

          expect(response).to be_success
          expect(get_chain_depth(middle_sha)).to eq(1)
          expect(get_chain_depth(new_sha)).to eq(2)
        end
      end
    end

    context 'with chain depth exceeding the maximum' do
      before do
        set_chain_depth(old_sha, max_chain_depth - 1)
      end

      it 'returns an error' do
        response = verifier.execute

        expect(response).to be_error
        expect(response.message).to match(/Pipeline chain depth exceeds maximum allowed/)
      end

      it 'does not create a new chain record' do
        verifier.execute

        expect(redis.exists?(redis_key(new_sha))).to be_falsey
      end
    end
  end
end
