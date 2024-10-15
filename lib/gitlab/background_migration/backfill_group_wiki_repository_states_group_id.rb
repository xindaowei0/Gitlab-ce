# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillGroupWikiRepositoryStatesGroupId < BackfillDesiredShardingKeyJob
      operation_name :backfill_group_wiki_repository_states_group_id
      feature_category :geo_replication
    end
  end
end
