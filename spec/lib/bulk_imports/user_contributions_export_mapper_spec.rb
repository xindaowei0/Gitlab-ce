# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkImports::UserContributionsExportMapper, :clean_gitlab_redis_shared_state, feature_category: :importers do
  let_it_be(:group_1) { create(:group) }
  let_it_be(:cached_users) { create_list(:user, 2) }
  let_it_be(:non_cached_users) { create_list(:user, 2) }

  let(:cached_user_ids) { cached_users.map(&:id) }
  let(:group_1_cache_key) { "bulk_imports/#{group_1.class.name}/#{group_1.id}/user_contribution_ids" }

  subject(:user_contributions_export_mapper) { described_class.new(group_1) }

  describe '#cache_user_contribution_ids' do
    before do
      Gitlab::Cache::Import::Caching.set_add(group_1_cache_key, cached_user_ids)
    end

    it 'adds a single user id to the cache set' do
      new_user_id = non_cached_users.first.id
      expected_cached_user_ids = (cached_user_ids << new_user_id).map(&:to_s)

      user_contributions_export_mapper.cache_user_contribution_ids(new_user_id)

      expect(Gitlab::Cache::Import::Caching.values_from_set(group_1_cache_key)).to match_array(expected_cached_user_ids)
    end

    it 'adds multiple user ids to the cache set' do
      new_user_ids = non_cached_users.map(&:id)
      expected_cached_user_ids = (cached_user_ids + new_user_ids).map(&:to_s)

      user_contributions_export_mapper.cache_user_contribution_ids(new_user_ids)

      expect(Gitlab::Cache::Import::Caching.values_from_set(group_1_cache_key)).to match_array(expected_cached_user_ids)
    end

    it 'does not add a duplicate user id twice' do
      new_user_id = cached_user_ids.first

      user_contributions_export_mapper.cache_user_contribution_ids(new_user_id)

      expect(
        Gitlab::Cache::Import::Caching.values_from_set(group_1_cache_key)
      ).to match_array(cached_user_ids.map(&:to_s))
    end
  end

  describe '#get_contributing_users' do
    it 'returns an ActiveRecord::Relation of users from the cached ids' do
      Gitlab::Cache::Import::Caching.set_add(group_1_cache_key, cached_user_ids)

      expect(user_contributions_export_mapper.get_contributing_users.to_a).to match_array(cached_users)
    end

    it 'returns an empty relation if no users were cached' do
      empty_relation = user_contributions_export_mapper.get_contributing_users

      expect(empty_relation).to be_empty
    end
  end

  describe '#clear_cache' do
    let(:project) { create(:project) }
    let(:group_2) { create(:group) }

    it 'clears the user contributions cache for the given portable' do
      user_contributions_export_mapper.cache_user_contribution_ids(cached_user_ids)

      expect { user_contributions_export_mapper.clear_cache }.to change {
        user_contributions_export_mapper.get_contributing_users.count
      }.from(2).to(0)
    end

    it 'only clears the cache for matching portable class and id' do
      allow(project).to receive(:id).and_return(group_1.id)

      project_user_contributions_mapper = described_class.new(project)
      group_2_user_contributions_mapper = described_class.new(group_2)

      project_user_contributions_mapper.cache_user_contribution_ids(cached_user_ids)
      group_2_user_contributions_mapper.cache_user_contribution_ids(cached_user_ids)

      expect { user_contributions_export_mapper.clear_cache }
        .to not_change { project_user_contributions_mapper.get_contributing_users.count }
        .and not_change { group_2_user_contributions_mapper.get_contributing_users.count }
    end
  end
end
