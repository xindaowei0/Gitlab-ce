# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class BackfillReservedStorageBytesInZoektIndices < BatchedMigrationJob
      feature_category :global_search

      def perform; end
    end
  end
end

Gitlab::BackgroundMigration::BackfillReservedStorageBytesInZoektIndices.prepend_mod
