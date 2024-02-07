# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillDefaultOrganizationOwnersAgain < BackfillDefaultOrganizationOwners # rubocop:disable Migration/BackgroundMigrationBaseClass -- Re-enqueueing existing class
      operation_name :backfill_default_organization_owners_again # This is used as the key on collecting metrics
    end
  end
end
