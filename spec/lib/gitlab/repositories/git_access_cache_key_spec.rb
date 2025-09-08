# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Repositories::GitAccessCacheKey, :aggregate_failures, feature_category: :system_access do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let(:actor) { user }
  let(:container) { project }
  let(:authentication_abilities) do
    Gitlab::Auth::Result.new(
      nil, project, :none, [:download_code]
    ).authentication_abilities
  end

  subject(:cache_key) do
    described_class.new(
      actor: actor,
      authentication_abilities: authentication_abilities,
      authentication_result_type: :some_type,
      git_command: 'git-upload-pack',
      container: container
    ).cache_key
  end

  describe 'the cache key structure' do
    it 'uses the key start in the cache key' do
      expect(cache_key).to include(described_class::KEY_START)
    end

    it 'includes the git command' do
      expect(cache_key).to include('cmd:git-upload-pack')
    end

    it 'produces 8-character hash from SHA256 for authentication abilities' do
      parts = cache_key.split(':')
      aa_index = parts.index('aa')
      hash_part = parts[aa_index + 1]

      expect(hash_part).to be_present
      expect(hash_part.length).to eq(8)
      expect(hash_part).to match(/\A[a-f0-9]{8}\z/)
    end

    it 'includes the auth result type' do
      expect(cache_key).to include("some_type")
    end

    context 'when actor is a User' do
      it 'uses the user_id in the cache key' do
        expect(cache_key).to include("u:#{user.id}")
      end

      it 'uses when the user was last updated in the cache key' do
        expect(cache_key).to include(user.updated_at.to_i.to_s)
      end
    end

    context 'when actor is ci' do
      let(:actor) { :ci }

      it 'uses the key id in the cache key' do
        expect(cache_key).to include("ci")
      end
    end

    context 'when a container is present' do
      it 'uses the container class name' do
        expect(cache_key).to include("project")
      end

      it 'uses the container id' do
        expect(cache_key).to include(container.id.to_s)
      end
    end

    context 'when a container is not present' do
      let(:container) { nil }

      it 'the key indicates there is no container' do
        expect(cache_key).to include("no-container")
      end
    end
  end
end
