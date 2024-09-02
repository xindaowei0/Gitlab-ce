# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class DeleteCiFinishedBuildChSyncEventsWithNullProjectId < BatchedMigrationJob
      feature_category :fleet_visibility

      def perform; end
    end
  end
end

Gitlab::BackgroundMigration::DeleteCiFinishedBuildChSyncEventsWithNullProjectId.prepend_mod
