# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillResourceIterationEventsNamespaceId < BatchedMigrationJob
      operation_name :update_namespace_id
      feature_category :team_planning
    end
  end
end
